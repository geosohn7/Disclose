import sys
import os

# Add backend to path
sys.path.append(os.path.join(os.path.dirname(__file__), ".."))

from services.llm import llm_service

def test_prompt_generation():
    suspect_data = {
        "name": "Test Suspect",
        "traits": ["Honest"],
        "manual_facts": {"Fact1": "True"},
        "report_text": "This is a FALSE report."
    }
    
    prompt = llm_service.construct_system_prompt(suspect_data, {})
    
    print("Generated Prompt:")
    print(prompt)
    
    if "This is a FALSE report" in prompt:
        print("\nSUCCESS: Report text found in prompt.")
    else:
        print("\nFAILURE: Report text NOT found in prompt.")

if __name__ == "__main__":
    test_prompt_generation()
