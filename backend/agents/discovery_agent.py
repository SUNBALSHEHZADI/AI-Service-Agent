from agents.base_agent import BaseAgent
from models.models import ServiceIntent, Provider, ReasoningLog
from db.mock_data import MOCK_PROVIDERS

class DiscoveryAgent(BaseAgent):
    def __init__(self):
        super().__init__("Provider Discovery Agent")

    async def process(self, intent: ServiceIntent, logs: list[ReasoningLog]) -> list[Provider]:
        thought = f"Retrieving candidate providers for service category: '{intent.service_type}'."
        
        # Reload db just to get the freshest sheet/JSON data
        from db.mock_data import load_db
        load_db()
        
        from db.mock_data import MOCK_PROVIDERS
        
        matches = []
        for p in MOCK_PROVIDERS:
            if p.service_type.lower() == intent.service_type.lower():
                matches.append(p)
                
        # If no providers exist in the DB, inject mock candidates for demonstration
        if not matches:
            if "ac" in intent.service_type.lower():
                matches = [
                    Provider(
                        id="prov_ac_01",
                        name="Ali AC Services",
                        service_type="AC Technician",
                        rating=4.8,
                        hourly_rate=1400.0,
                        location="G-13, Islamabad",
                        availability=True,
                        work_experience="8 years experience",
                        success_rate="98% success rate",
                        latitude=33.65,
                        longitude=72.96
                    ),
                    Provider(
                        id="prov_ac_02",
                        name="Yasir AC Repairs",
                        service_type="AC Technician",
                        rating=4.2,
                        hourly_rate=1800.0,
                        location="G-11, Islamabad",
                        availability=True,
                        work_experience="4 years experience",
                        success_rate="92% success rate",
                        latitude=33.66,
                        longitude=72.99
                    ),
                    Provider(
                        id="prov_ac_03",
                        name="Kashif AC Master",
                        service_type="AC Technician",
                        rating=4.5,
                        hourly_rate=1500.0,
                        location="F-10, Islamabad",
                        availability=True,
                        work_experience="6 years experience",
                        success_rate="95% success rate",
                        latitude=33.69,
                        longitude=73.01
                    )
                ]
            else:
                matches = [
                    Provider(
                        id="prov_gen_01",
                        name="Sajid Plumber Shop",
                        service_type=intent.service_type,
                        rating=4.7,
                        hourly_rate=1200.0,
                        location=intent.location or "G-11, Islamabad",
                        availability=True,
                        work_experience="5 years experience",
                        success_rate="94% success rate",
                        latitude=33.66,
                        longitude=72.99
                    ),
                    Provider(
                        id="prov_gen_02",
                        name="Babar General Works",
                        service_type=intent.service_type,
                        rating=4.1,
                        hourly_rate=1600.0,
                        location="F-10, Islamabad",
                        availability=True,
                        work_experience="3 years experience",
                        success_rate="89% success rate",
                        latitude=33.69,
                        longitude=73.01
                    )
                ]
        
        output = [p.dict() for p in matches]
        self.add_log(logs, "sheet_search", thought, {"found_count": len(matches), "providers": output})
        return matches
