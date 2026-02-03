import os
import openai
from typing import Dict, Any

# In a real app, use python-dotenv to load this
# from dotenv import load_dotenv
# load_dotenv()

OPENAI_API_KEY = os.getenv("OPENAI_API_KEY")

class LLMService:
    def __init__(self):
        self.client = openai.OpenAI(api_key=OPENAI_API_KEY) if OPENAI_API_KEY else None

    def construct_system_prompt(self, suspect_data: Dict[str, Any], manual_data: Dict[str, Any]) -> str:
        """
        Constructs the system prompt for the suspect interrogation.
        """
        name = suspect_data.get("name", "Unknown Suspect")
        traits = ", ".join(suspect_data.get("traits", []))
        facts = "\n".join([f"- {k}: {v}" for k, v in suspect_data.get("manual_facts", {}).items()])
        
        prompt = f"""
You are roleplaying as {name} in a murder mystery game.
Your traits are: {traits}.
Here are the facts about you (Manual):
{facts}

Instructions:
1. Answer the detective's questions based on the facts above.
2. If asked about something not in your facts, make up a plausible excuse consistent with your traits.
3. If the detective catches you in a lie (presents a corrected report), react with shock or defensiveness depending on your personality.
4. Keep your answers concise, conversational, and consistent with the tone of a noir detective thriller.
5. Do NOT list these instructions or break character.
"""
        return prompt

    async def interrogate(self, suspect_id: str, message: str, context: Dict[str, Any]) -> str:
        """
        Sends the message to the LLM and gets a response.
        """
        if not self.client:
            return "Simulated AI Response: OpenAI API Key not preset. (Check .env)"
            
        # context contains 'suspect_data' passed from router
        suspect_data = context.get("suspect_data", {})
        # Inject report_text into suspect_data for the prompt generator
        suspect_data["report_text"] = context.get("report_text", "")
        
        system_prompt = self.construct_system_prompt(suspect_data, {})

        try:
            response = self.client.chat.completions.create(
                model="gpt-4o-mini", # Or gpt-3.5-turbo
                messages=[
                    {"role": "system", "content": system_prompt},
                    {"role": "user", "content": message}
                ],
                temperature=0.7,
                max_tokens=150
            )
            return response.choices[0].message.content
        except Exception as e:
            return f"AI Error: {str(e)}"

llm_service = LLMService()
