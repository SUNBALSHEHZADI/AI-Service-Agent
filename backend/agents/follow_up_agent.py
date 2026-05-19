from agents.base_agent import BaseAgent
from models.models import ServiceIntent, Provider, BookingSimulation, ReasoningLog
from core.groq_client import groq_client

class FollowUpAgent(BaseAgent):
    def __init__(self):
        super().__init__("Follow-Up & Reminder Agent")

    async def process(self, data: dict, logs: list[ReasoningLog]) -> str:
        thought = "Generating a polite, multilingual booking confirmation and scheduling a reminder message."
        
        intent = data.get("intent")
        provider = data.get("provider")
        booking = data.get("booking")
        language = intent.language_detected if intent else "Roman Urdu"

        prompt = f"""
        Generate a friendly confirmation message for a real-world service booking in Pakistan.
        Query Language: {language}
        Service: {intent.service_type if intent else 'AC repair'}
        Provider: {provider.name if provider else 'Ali AC Services'}
        Arrival Time: {booking.estimated_arrival if booking else '10:00 AM'}
        
        The message should match the style of the language (English, Urdu, or Roman Urdu).
        Keep it to 2 sentences max. Do not include markdown code block tags.
        """
        
        system_prompt = "You are a professional customer support assistant. Output ONLY the friendly confirmation message."
        
        response_text = groq_client.generate_completion(prompt, system_prompt)
        
        if not response_text:
            response_text = f"Your booking with {provider.name} is confirmed for {booking.estimated_arrival}. A reminder is scheduled."

        # Explicitly mention the follow-up reminder schedule
        reminder_schedule = "Reminder scheduled 1 hour before appointment"
        
        output = {
            "message": response_text,
            "reminder": reminder_schedule
        }
        
        self.add_log(logs, "followup_generate", thought, output)
        return response_text
