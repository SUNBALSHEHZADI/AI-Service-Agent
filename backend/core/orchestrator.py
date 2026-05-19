import os
import json
import uuid
from datetime import datetime
from agents.language_agent import LanguageAgent
from agents.intent_agent import IntentAgent
from agents.location_agent import LocationAgent
from agents.discovery_agent import DiscoveryAgent
from agents.profiling_agent import ProfilingAgent
from agents.routing_agent import RoutingAgent
from agents.negotiator_agent import NegotiatorAgent
from agents.ranking_agent import RankingAgent
from agents.booking_agent import BookingAgent
from agents.follow_up_agent import FollowUpAgent

from models.models import OrchestrationResponse, ReasoningLog

def log_antigravity_trace(user_id: str, query: str, logs: list, final_response: str):
    log_file = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'antigravity.log')
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    try:
        with open(log_file, 'a', encoding='utf-8') as f:
            f.write(f"\n================================================================================\n")
            f.write(f"[{timestamp}] ANTIGRAVITY 10-AGENT EXECUTION TRACE\n")
            f.write(f"User ID: {user_id}\n")
            f.write(f"Query: \"{query}\"\n")
            f.write(f"--------------------------------------------------------------------------------\n")
            for i, log in enumerate(logs, 1):
                f.write(f"Agent {i}: {log.agent}\n")
                f.write(f"  Action: {log.action}\n")
                f.write(f"  Thought: {log.thought}\n")
                
                # Format output nicely
                output_val = log.output
                if hasattr(output_val, 'dict'):
                    output_val = output_val.dict()
                
                output_str = ""
                if isinstance(output_val, (dict, list)):
                    output_str = json.dumps(output_val, indent=2)
                else:
                    output_str = str(output_val)
                
                indented_output = "\n".join(f"    {line}" for line in output_str.split("\n"))
                f.write(f"  Output:\n{indented_output}\n")
                f.write(f"--------------------------------------------------------------------------------\n")
            f.write(f"Final Response: \"{final_response}\"\n")
            f.write(f"================================================================================\n")
    except Exception as e:
        print(f"Error writing to antigravity.log: {e}")

class ServiceOrchestrator:
    def __init__(self):
        self.language_agent = LanguageAgent()
        self.intent_agent = IntentAgent()
        self.location_agent = LocationAgent()
        self.discovery_agent = DiscoveryAgent()
        self.profiling_agent = ProfilingAgent()
        self.routing_agent = RoutingAgent()
        self.negotiator_agent = NegotiatorAgent()
        self.ranking_agent = RankingAgent()
        self.booking_agent = BookingAgent()
        self.follow_up_agent = FollowUpAgent()

    async def execute(self, user_id: str, query: str) -> OrchestrationResponse:
        logs = []
        session_id = str(uuid.uuid4())
        
        # 1. Language Recognition
        language = await self.language_agent.process(query, logs)
        
        # 2. Intent Extraction
        intent = await self.intent_agent.process(query, logs)
        intent.language_detected = language # update language preference
        
        # 3. Location Resolution
        location_data = await self.location_agent.process(intent, logs)
        
        # 4. Provider Discovery
        providers = await self.discovery_agent.process(intent, logs)
        
        # 5. Behavioral Profiling
        profiles = await self.profiling_agent.process(providers, logs)
        
        # 6. Routing & Distance
        routing_data = {
            "coordinates": location_data.get("coordinates"),
            "providers": providers
        }
        providers_with_distance = await self.routing_agent.process(routing_data, logs)
        
        # 7. Rate Negotiator
        negotiator_data = {
            "budget_constraint": intent.budget_constraint,
            "providers": providers_with_distance
        }
        negotiations = await self.negotiator_agent.process(negotiator_data, logs)
        
        # 8. Decision & Ranking
        ranking_data = {
            "providers": providers_with_distance,
            "profiles": profiles,
            "negotiations": negotiations
        }
        ranking_result = await self.ranking_agent.process(ranking_data, logs)
        
        ranked_providers = ranking_result.get("ranked_providers", [])
        selected_provider = ranking_result.get("selected_provider")
        reasoning = ranking_result.get("reasoning", "")
        
        booking = None
        final_response = ""
        
        if not selected_provider:
            final_response = f"Sorry, any {intent.service_type} does not exist near to you in {intent.location}."
        else:
            # 9. Booking Simulation
            booking = await self.booking_agent.process(selected_provider, logs)
            
            # 10. Follow-Up Message
            follow_up_data = {
                "intent": intent,
                "provider": selected_provider,
                "booking": booking
            }
            final_response = await self.follow_up_agent.process(follow_up_data, logs)

        # Log trace to backend/antigravity.log
        log_antigravity_trace(user_id, query, logs, final_response)
        
        # Build the exact JSON trace matching the VS Code screenshot
        trace_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), "logs", "traces")
        os.makedirs(trace_dir, exist_ok=True)
        
        # Convert reasoning logs into JSON structure
        steps_executed = []
        for log in logs:
            out_val = log.output
            if hasattr(out_val, "dict"):
                out_val = out_val.dict()
            elif isinstance(out_val, list):
                out_val = [item.dict() if hasattr(item, "dict") else item for item in out_val]
                
            steps_executed.append({
                "name": log.agent,
                "tool_called": log.action,
                "input": {"text": query} if log.agent == "Language Recognition Agent" or log.agent == "Intent Understanding Agent" else {"data": log.thought},
                "output": out_val,
                "status": "SUCCESS"
            })
            
        trace_data = {
            "session_id": session_id,
            "timestamp": datetime.now().isoformat(),
            "user_id": user_id or "usr_islamabad_901",
            "user_message": query,
            "workplan": {
                "goal": f"Handle user request for {intent.service_type} in {intent.location} with budget {intent.budget_constraint or 'no constraint'}",
                "steps_planned": [
                    "Extract intent from user message",
                    "Resolve location to lat/lng",
                    "Search for available providers",
                    "Rank providers based on 6-factor algorithm",
                    "Handle budget constraints",
                    "Simulate booking and notifications",
                    "Generate trace and summary"
                ]
            },
            "steps_executed": steps_executed
        }
        
        trace_path = os.path.join(trace_dir, f"{session_id}.json")
        try:
            with open(trace_path, "w", encoding="utf-8") as f:
                json.dump(trace_data, f, indent=2)
        except Exception as e:
            print(f"Error writing session trace JSON: {e}")

        return OrchestrationResponse(
            intent=intent,
            providers=ranked_providers,
            selected_provider=selected_provider,
            booking=booking,
            logs=logs,
            final_response=final_response
        )
