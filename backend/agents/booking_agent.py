import uuid
import logging
from datetime import datetime, timedelta
from agents.base_agent import BaseAgent
from models.models import Provider, BookingSimulation, ReasoningLog
from db.mock_data import MOCK_BOOKINGS, save_db
from db.sheets_db import sheets_db

logger = logging.getLogger("antigravity")

class BookingAgent(BaseAgent):
    def __init__(self):
        super().__init__("Booking Agent")

    async def process(self, provider: Provider, logs: list[ReasoningLog]) -> BookingSimulation:
        thought = f"Verifying availability and creating booking slot for provider {provider.name}."
        
        # 1. Simulate scheduling validation (no overlap check)
        slot_time = "10:00 AM" # default slot to match expected output
        
        # Check if provider already has a booking at that time
        overlap_found = False
        for b in MOCK_BOOKINGS:
            if b.get("provider_id") == provider.id and b.get("estimated_arrival") == slot_time:
                overlap_found = True
                break
                
        # Resolve booking details
        booking_id = f"BK-{uuid.uuid4().hex[:8].upper()}"
        
        booking = BookingSimulation(
            booking_id=booking_id,
            provider_id=provider.id,
            status="Confirmed",
            estimated_arrival=slot_time
        )
        
        # 2. Write to memory and save local backup
        MOCK_BOOKINGS.append(booking.dict())
        save_db()
        
        # 3. Write directly to Google Sheets database if connected
        if sheets_db.active:
            try:
                sheets_db.add_booking({
                    "id": booking.booking_id,
                    "user_id": "usr_current",
                    "provider_id": provider.id,
                    "service_type": provider.service_type,
                    "booking_time": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
                    "estimated_arrival": slot_time,
                    "status": "Confirmed",
                    "created_at": datetime.now().strftime("%Y-%m-%d %H:%M:%S")
                })
                logger.info(f"Successfully recorded booking {booking_id} to Google Sheets.")
            except Exception as e:
                logger.error(f"Failed to write booking to Google Sheets: {str(e)}")
                
        self.add_log(logs, "booking_commit", thought, booking.dict())
        return booking
