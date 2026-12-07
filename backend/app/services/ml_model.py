"""Loads trained models if they exist. If not, the API still works using rules only."""
import os
from typing import Optional

import joblib

from ..ml_features import normalize, url_features

MODEL_DIR = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "..", "..", "models")
)
_text_model = None
_url_model = None
_loaded = False


def _load() -> None:
    global _text_model, _url_model, _loaded
    if _loaded:
        return
    _loaded = True
    for name in ("text_model", "url_model"):
        path = os.path.join(MODEL_DIR, f"{name}.joblib")
        if os.path.exists(path):
            try:
                model = joblib.load(path)
                if name == "text_model":
                    _text_model = model
                else:
                    _url_model = model
            except Exception as exc:  # corrupted file / sklearn version change
                print(f"Could not load {path}: {exc}")


def reload_models() -> None:
    global _loaded
    _loaded = False
    _load()


def status() -> dict:
    _load()
    return {"text_model": _text_model is not None, "url_model": _url_model is not None}


def text_proba(text: str) -> Optional[float]:
    """Probability (0-1) that the text is a scam/phishing message."""
    _load()
    if _text_model is None:
        return None
    return float(_text_model.predict_proba([normalize(text)])[0][1])


def url_proba(url: str) -> Optional[float]:
    _load()
    if _url_model is None:
        return None
    return float(_url_model.predict_proba([url_features(url)])[0][1])
