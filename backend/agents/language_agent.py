from agents.base_agent import BaseAgent
from models.models import ReasoningLog
from core.groq_client import groq_client
import json

class LanguageAgent(BaseAgent):
    def __init__(self):
        super().__init__("Language Recognition Agent")

    async def process(self, query: str, logs: list[ReasoningLog]) -> str:
        prompt = f"Detect the language of the following user query. Respond with exactly one of these values: 'English', 'Urdu', or 'Roman Urdu'.\nQuery: \"{query}\""
        
        system_prompt = "You are a language detection agent. Output ONLY the detected language name, e.g., 'Roman Urdu' or 'English' or 'Urdu'."
        
        detected = groq_client.generate_completion(prompt, system_prompt)
        
        # Cleanup response just in case
        detected = detected.replace('"', '').replace("'", "").strip()
        if "Roman" in detected or "roman" in detected:
            detected = "Roman Urdu"
        elif "Urdu" in detected or "urdu" in detected:
            detected = "Urdu"
        else:
            detected = "English"

        self.add_log(
            logs,
            action="language_detect",
            thought=f"Analyzing user input to detect query language dialect.",
            output=detected
        )
        return detected
