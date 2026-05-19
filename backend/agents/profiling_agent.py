from agents.base_agent import BaseAgent
from models.models import ReasoningLog, Provider

class ProfilingAgent(BaseAgent):
    def __init__(self):
        super().__init__("Behavioral Profiling Agent")

    async def process(self, providers: list[Provider], logs: list[ReasoningLog]) -> dict:
        thought = "Analyzing provider profiles and ratings to calculate reliability scores out of 100."
        
        profiles = {}
        for p in providers:
            # Formula: Base score on rating (e.g. 5.0 -> 100, 4.0 -> 80)
            # Subtract or modify based on mock metrics
            base_score = int(p.rating * 20.0)
            
            # Simple profile remarks
            if base_score >= 90:
                remark = "Excellent history, highly reliable, positive customer reviews."
            elif base_score >= 80:
                remark = "Good history, reliable with minor delay history."
            else:
                remark = "Moderate history, average customer ratings."
                
            profiles[p.id] = {
                "reliability_score": base_score,
                "remarks": remark
            }
            
        self.add_log(logs, "profile_evaluate", thought, {"profiles": profiles})
        return profiles
