from agents.base_agent import BaseAgent
from models.models import ReasoningLog, ServiceIntent
import re

class LocationAgent(BaseAgent):
    def __init__(self):
        super().__init__("Location Resolution Agent")

    async def process(self, intent: ServiceIntent, logs: list[ReasoningLog]) -> dict:
        location_text = intent.location
        thought = f"Resolving textual location '{location_text}' to mock geocoordinates."
        
        # Simple coordinate database for Islamabad/Lahore neighborhoods
        mock_coords = {
            "G-13": {"lat": 33.65, "lng": 72.96},
            "G-11": {"lat": 33.66, "lng": 72.99},
            "F-10": {"lat": 33.69, "lng": 73.01},
            "F-11": {"lat": 33.68, "lng": 72.99},
            "Gulberg": {"lat": 31.52, "lng": 74.34},
            "DHA": {"lat": 31.47, "lng": 74.45},
            "DHA Phase 6": {"lat": 31.45, "lng": 74.48},
            "Saddar": {"lat": 33.60, "lng": 73.05}
        }
        
        # Match using fuzzy check
        matched_coords = None
        for key, coords in mock_coords.items():
            if re.search(r'\b' + re.escape(key.lower()) + r'\b', location_text.lower()):
                matched_coords = coords
                break
                
        # Default coordinates if no match (e.g. Central Islamabad G-9)
        if not matched_coords:
            matched_coords = {"lat": 33.67, "lng": 73.03}
            
        output = {
            "resolved_location": location_text,
            "coordinates": matched_coords
        }
        
        self.add_log(logs, "geocode_resolve", thought, output)
        return output
