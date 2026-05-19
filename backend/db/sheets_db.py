import os
import logging
import gspread
from google.oauth2.service_account import Credentials

logger = logging.getLogger("antigravity")

# Default settings
DEFAULT_CREDENTIALS_FILE = os.path.join(os.path.dirname(os.path.dirname(__file__)), "credentials.json")
DEFAULT_SHEET_URL = os.environ.get("GOOGLE_SHEET_URL", "https://docs.google.com/spreadsheets/d/your_spreadsheet_id_here/edit")

class SheetsDB:
    def __init__(self):
        self.active = False
        self.client = None
        self.spreadsheet = None
        
        credentials_file = os.environ.get("GOOGLE_CREDENTIALS_FILE", DEFAULT_CREDENTIALS_FILE)
        sheet_url = os.environ.get("GOOGLE_SHEET_URL", DEFAULT_SHEET_URL)
        
        if not os.path.exists(credentials_file):
            logger.warning(f"Google credentials file not found at {credentials_file}. Operating in local JSON fallback mode.")
            return

        if "your_spreadsheet_id_here" in sheet_url or not sheet_url:
            logger.warning("Google Sheet URL is not configured. Operating in local JSON fallback mode.")
            return

        try:
            scopes = [
                'https://www.googleapis.com/auth/spreadsheets',
                'https://www.googleapis.com/auth/drive'
            ]
            creds = Credentials.from_service_account_file(credentials_file, scopes=scopes)
            self.client = gspread.authorize(creds)
            self.spreadsheet = self.client.open_by_url(sheet_url)
            self.active = True
            logger.info("Successfully connected to Google Spreadsheet database.")
            self._init_sheets()
        except Exception as e:
            logger.error(f"Failed to connect to Google Spreadsheet: {str(e)}. Operating in local JSON fallback mode.")
            self.active = False

    def _init_sheets(self):
        # Define headers for worksheets
        self.users_headers = ["id", "name", "email", "contact_number", "location", "password", "created_at"]
        self.providers_headers = [
            "id", "name", "service_type", "rating", "hourly_rate", 
            "location", "availability", "email", "contact_number", 
            "work_experience", "availability_hours", "password"
        ]
        self.bookings_headers = [
            "id", "user_id", "provider_id", "service_type", 
            "booking_time", "estimated_arrival", "status", "created_at"
        ]
        self.logs_headers = ["id", "timestamp", "user_id", "query", "agent_name", "action", "thought", "output"]
        
        self.users_sheet = self._get_or_create("Users", self.users_headers)
        self.providers_sheet = self._get_or_create("Providers", self.providers_headers)
        self.bookings_sheet = self._get_or_create("Bookings", self.bookings_headers)
        self.logs_sheet = self._get_or_create("Agent Logs", self.logs_headers)

    def _get_or_create(self, title, headers):
        try:
            sheet = self.spreadsheet.worksheet(title)
            # Ensure headers are set if empty
            if not sheet.row_values(1):
                sheet.append_row(headers)
            return sheet
        except gspread.exceptions.WorksheetNotFound:
            sheet = self.spreadsheet.add_worksheet(title=title, rows="1000", cols=str(len(headers)))
            sheet.append_row(headers)
            return sheet
        except Exception as e:
            logger.error(f"Error initializing sheet {title}: {str(e)}")
            return None

    # --- Users ---
    def get_users(self):
        if not self.active or not self.users_sheet:
            return []
        try:
            records = self.users_sheet.get_all_records()
            return records
        except Exception as e:
            logger.error(f"Failed to read users from Sheets: {str(e)}")
            return []

    def add_user(self, user_dict):
        if not self.active or not self.users_sheet:
            return False
        try:
            row = [user_dict.get(h, "") for h in self.users_headers]
            self.users_sheet.append_row(row)
            return True
        except Exception as e:
            logger.error(f"Failed to add user to Sheets: {str(e)}")
            return False

    # --- Providers ---
    def get_providers(self):
        if not self.active or not self.providers_sheet:
            return []
        try:
            records = self.providers_sheet.get_all_records()
            # Convert numeric columns appropriately
            for r in records:
                try:
                    r["rating"] = float(r.get("rating", 0.0))
                except:
                    r["rating"] = 0.0
                try:
                    r["hourly_rate"] = float(r.get("hourly_rate", 0.0))
                except:
                    r["hourly_rate"] = 0.0
                # Ensure availability is boolean
                avail = str(r.get("availability", "")).lower()
                r["availability"] = avail in ("true", "1", "yes")
            return records
        except Exception as e:
            logger.error(f"Failed to read providers from Sheets: {str(e)}")
            return []

    def add_provider(self, provider_dict):
        if not self.active or not self.providers_sheet:
            return False
        try:
            row = [str(provider_dict.get(h, "")) for h in self.providers_headers]
            self.providers_sheet.append_row(row)
            return True
        except Exception as e:
            logger.error(f"Failed to add provider to Sheets: {str(e)}")
            return False

    # --- Bookings ---
    def get_bookings(self):
        if not self.active or not self.bookings_sheet:
            return []
        try:
            records = self.bookings_sheet.get_all_records()
            return records
        except Exception as e:
            logger.error(f"Failed to read bookings from Sheets: {str(e)}")
            return []

    def add_booking(self, booking_dict):
        if not self.active or not self.bookings_sheet:
            return False
        try:
            row = [str(booking_dict.get(h, "")) for h in self.bookings_headers]
            self.bookings_sheet.append_row(row)
            return True
        except Exception as e:
            logger.error(f"Failed to add booking to Sheets: {str(e)}")
            return False

    # --- Logs ---
    def add_agent_log(self, log_dict):
        if not self.active or not self.logs_sheet:
            return False
        try:
            row = [str(log_dict.get(h, "")) for h in self.logs_headers]
            self.logs_sheet.append_row(row)
            return True
        except Exception as e:
            logger.error(f"Failed to add log to Sheets: {str(e)}")
            return False

# Single shared instance
sheets_db = SheetsDB()
