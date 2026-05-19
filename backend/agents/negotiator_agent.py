from agents.base_agent import BaseAgent
from models.models import ReasoningLog, Provider

class NegotiatorAgent(BaseAgent):
    def __init__(self):
        super().__init__("Rate Negotiator Agent")

    async def process(self, data: dict, logs: list[ReasoningLog]) -> dict:
        # data format: {"budget_constraint": float, "providers": list[Provider]}
        budget = data.get("budget_constraint")
        providers = data.get("providers", [])
        
        thought = f"Checking provider hourly rates against target budget constraint: {budget if budget else 'No constraint'}."
        
        negotiations = {}
        for p in providers:
            hourly = p.hourly_rate
            if not budget:
                status = "COMPLIANT"
                reason = "No user budget constraint specified."
            elif hourly <= budget:
                status = "COMPLIANT"
                reason = f"Provider rate {hourly} PKR falls within budget limits."
            else:
                # Flag as premium / negotiation required
                status = "NEGOTIATION_REQUIRED"
                reason = f"Provider rate {hourly} PKR exceeds target budget constraint of {budget} PKR."
                
            negotiations[p.id] = {
                "status": status,
                "hourly_rate": hourly,
                "reason": reason
            }
            
        self.add_log(logs, "rate_check", thought, {"negotiations": negotiations})
        return negotiations
