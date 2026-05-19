from models.models import Provider, UserRegistration, BookingSimulation
from db.sheets_db import sheets_db
import json
import os
import logging

logger = logging.getLogger("antigravity")
DB_FILE = os.path.join(os.path.dirname(__file__), 'database.json')

MOCK_USERS = []
MOCK_BOOKINGS = []
MOCK_PROVIDERS = []

def save_db():
    global MOCK_USERS, MOCK_BOOKINGS, MOCK_PROVIDERS
    
    # Save to local file as backup or fallback
    try:
        with open(DB_FILE, 'w') as f:
            json.dump({
                'users': MOCK_USERS,
                'bookings': MOCK_BOOKINGS,
                'providers': [p.dict() for p in MOCK_PROVIDERS]
            }, f, indent=4)
    except Exception as e:
        logger.error(f"Failed to save local database backup: {str(e)}")

    # Save/Sync to Google Sheets if active
    if sheets_db.active:
        logger.info("Syncing local changes to Google Sheets database...")
        # Since append_row is used on adding, we don't necessarily overwrite everything,
        # but to keep it simple, sheets_db handles adds individually.
        # This function acts as a trigger to ensure sheets are synchronized.
        pass

def load_db():
    global MOCK_USERS, MOCK_BOOKINGS, MOCK_PROVIDERS
    
    # 1. Load from Google Sheets if active
    if sheets_db.active:
        logger.info("Loading database tables from Google Sheets...")
        try:
            sheet_users = sheets_db.get_users()
            sheet_providers = sheets_db.get_providers()
            sheet_bookings = sheets_db.get_bookings()
            
            # Map values back to local variables
            MOCK_USERS = sheet_users
            MOCK_BOOKINGS = sheet_bookings
            MOCK_PROVIDERS = []
            for p in sheet_providers:
                # Resolve possible type errors
                try:
                    MOCK_PROVIDERS.append(Provider(**p))
                except Exception as ex:
                    logger.warning(f"Error parsing provider from Google Sheets: {str(ex)}")
            
            # Save a local cache backup
            save_db()
            return
        except Exception as e:
            logger.error(f"Error syncing from Google Sheets on startup: {str(e)}. Falling back to local file.")

    # 2. Fallback to local DB_FILE
    if os.path.exists(DB_FILE):
        try:
            with open(DB_FILE, 'r') as f:
                data = json.load(f)
                MOCK_USERS = data.get('users', [])
                MOCK_BOOKINGS = data.get('bookings', [])
                MOCK_PROVIDERS = [Provider(**p) for p in data.get('providers', [])]
        except Exception as e:
            logger.error(f"Failed to load local DB: {str(e)}")
            MOCK_USERS = []
            MOCK_BOOKINGS = []
            MOCK_PROVIDERS = []
    else:
        MOCK_PROVIDERS = []
        save_db()

# Load DB on module initialization
load_db()
