import os
from groq import Groq
import logging

logger = logging.getLogger("antigravity")

# Default Groq Key placeholder (configured in .env)
DEFAULT_GROQ_KEY = "your_groq_api_key_here"

class GroqClient:
    def __init__(self):
        api_key = os.environ.get("GROQ_API_KEY", DEFAULT_GROQ_KEY)
        if not api_key or api_key == "your_groq_api_key_here":
            api_key = DEFAULT_GROQ_KEY
        
        self.client = None
        try:
            self.client = Groq(api_key=api_key)
        except Exception as e:
            logger.error(f"Failed to initialize Groq Client: {str(e)}")

    def generate_completion(self, prompt: str, system_prompt: str = "You are a helpful AI assistant.") -> str:
        if not self.client:
            logger.warning("Groq client not initialized. Falling back to default mock responses.")
            return ""

        # List of models to try in sequence in case of rate limits or model unavailability
        models = ["llama-3.3-70b-versatile", "llama-3.1-8b-instant", "llama3-70b-8192", "llama3-8b-8192", "mixtral-8x7b-32768"]
        
        for model in models:
            try:
                chat_completion = self.client.chat.completions.create(
                    messages=[
                        {"role": "system", "content": system_prompt},
                        {"role": "user", "content": prompt}
                    ],
                    model=model,
                    temperature=0.1,
                    max_tokens=1000,
                )
                return chat_completion.choices[0].message.content.strip()
            except Exception as e:
                logger.warning(f"Groq API call failed with model {model}: {str(e)}. Trying next model...")
                continue
        
        logger.error("All Groq models failed. Returning empty response.")
        return ""

# Single shared instance
groq_client = GroqClient()
