import json
import os
from typing import Dict, Any, Optional

DATA_PATH = os.path.join(os.path.dirname(__file__), "..", "data", "episode1.json")

class GameLogic:
    def __init__(self):
        self.data = self._load_data()

    def _load_data(self) -> Dict[str, Any]:
        """Loads the episode data from JSON."""
        if not os.path.exists(DATA_PATH):
            raise FileNotFoundError(f"Data file not found at {DATA_PATH}")
        with open(DATA_PATH, "r", encoding="utf-8") as f:
            return json.load(f)

    def get_episode_info(self) -> Dict[str, Any]:
        """Returns basic episode info."""
        return {
            "episode_id": self.data.get("episode_id"),
            "title": self.data.get("title"),
            "suspects": self.data.get("suspects"),
            "pages": self.data.get("pages")
        }

    def verify_correction(self, page_id: str, selected_text: str, correction: str) -> Dict[str, Any]:
        """
        Verifies if the user's correction matches a known contradiction.
        Returns result dict with 'valid', 'message', and optional 'unlocks'.
        """
        pages = self.data.get("pages", [])
        target_page = next((p for p in pages if p["page_id"] == page_id), None)
        
        if not target_page:
            return {"valid": False, "message": "Page not found."}

        contradictions = target_page.get("contradictions", [])
        
        # Normalize strings for comparison (lowercase, strip)
        sel_norm = selected_text.strip().lower()
        
        for c in contradictions:
            if c["target_text"].strip().lower() in sel_norm: 
                # Check if the correction is semantically similar or matches expected
                # For MVP we check exact expected match or simple key phrases
                # In a real game, this might use LLM or vector similarity.
                # Here we stick to a simpler check or exact match for now.
                
                # If the user provides the correct text:
                if correction.strip().lower() == c["corrected_text"].strip().lower():
                    return {
                        "valid": True,
                        "message": c["success_message"],
                        "clue_id": c["clue_id"]
                    }
        
        return {"valid": False, "message": "That doesn't seem to be a contradiction or the correction is wrong."}

logic_service = GameLogic()
