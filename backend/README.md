# ScamShield AI backend v0.2 (hybrid: rules + trained models)

    cd backend
    python -m venv .venv
    .venv\Scripts\activate
    pip install -r requirements.txt
    uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

GET  /health         -> {"status":"ok","models":{"text_model":bool,"url_model":bool}}
POST /analyze        {"type":"text"|"link"|"email","content":"..."}
POST /feedback       {"content":"...","correct_label":"scam"|"safe"}
POST /reload-models  load newly trained models without restarting

Without trained models the API still works (rules + link heuristics + email header checks).
With models in backend/models/, it also uses the learned text and URL models.
See data/README.md for how to get data and train.
