from agents.base_agent import BaseAgent
from models.models import Provider, ReasoningLog

class RankingAgent(BaseAgent):
    def __init__(self):
        super().__init__("Decision & Ranking Agent")

    async def process(self, data: dict, logs: list[ReasoningLog]) -> dict:
        # data format: {"providers": list[Provider], "profiles": dict, "negotiations": dict}
        providers = data.get("providers", [])
        profiles = data.get("profiles", {})
        negotiations = data.get("negotiations", {})
        
        if not providers:
            self.add_log(logs, "decide_rank", "Ranking providers based on distance, profile, and budget compliance.", "No providers available.")
            return {"ranked_providers": [], "selected_provider": None}

        scored_providers = []
        for p in providers:
            p_profile = profiles.get(p.id, {"reliability_score": 80, "remarks": "Average history"})
            p_negotiation = negotiations.get(p.id, {"status": "COMPLIANT", "hourly_rate": p.hourly_rate})
            
            # --- Scoring Formula ---
            # 1. Rating contribution: rating out of 5 (e.g. 5.0 -> 30 pts)
            rating_score = (p.rating / 5.0) * 30.0
            
            # 2. Distance contribution: closer is better (e.g. 0km -> 30 pts, 15km -> 0 pts)
            dist = p.distance_km if p.distance_km is not None else 10.0
            distance_score = max(0.0, 30.0 - (dist * 2.0))
            
            # 3. Behavioral contribution: reliability score (e.g. 100 -> 20 pts)
            behavior_score = (p_profile.get("reliability_score", 80) / 100.0) * 20.0
            
            # 4. Price contribution: lower rate is better (e.g. 500 PKR -> 20 pts, 3000 PKR -> 0 pts)
            price_score = max(0.0, 20.0 - (p.hourly_rate / 150.0))
            
            total_score = rating_score + distance_score + behavior_score + price_score
            
            # Penalty if out of budget range
            if p_negotiation.get("status") == "NEGOTIATION_REQUIRED":
                total_score -= 25.0 # penalty
                
            scored_providers.append((total_score, p))
            
        # Sort by total score descending
        scored_providers.sort(key=lambda x: x[0], reverse=True)
        ranked_list = [item[1] for item in scored_providers]
        selected = ranked_list[0]
        
        # Build advanced reasoning explanation
        reasoning = (
            f"Closest available provider with high rating. "
            f"Selected {selected.name} ({selected.distance_km} km away, rating: {selected.rating}) "
            f"because they offer the best balance of proximity, budget compliance, and a reliability score."
        )
        
        output = {
            "selected_provider": selected,
            "ranked_providers": ranked_list,
            "reasoning": reasoning
        }
        
        self.add_log(logs, "decide_rank", "Unified decision utility calculation completed.", {"selected": selected.name, "reasoning": reasoning})
        return output
