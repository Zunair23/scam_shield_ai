"""Train the scam/phishing TEXT model.

    python -m ml.train_text --data data/text.csv data/local.csv --extra data/feedback.csv

CSV format: columns  text,label   (label: 1 = scam/phishing, 0 = legitimate)
"""
import argparse
import json
import os

import joblib
import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import classification_report, confusion_matrix
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline

from app.ml_features import normalize


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--data", nargs="+", required=True)
    ap.add_argument("--extra", nargs="*", default=[], help="e.g. data/feedback.csv")
    ap.add_argument("--out", default="models/text_model.joblib")
    ap.add_argument("--min-df", type=int, default=2)
    args = ap.parse_args()

    frames = []
    for path in args.data + args.extra:
        if os.path.exists(path):
            df = pd.read_csv(path)
            frames.append(df[["text", "label"]])
            print(f"loaded {len(df):6d} rows from {path}")
        else:
            print(f"skip (not found): {path}")
    data = pd.concat(frames, ignore_index=True).dropna()
    data["label"] = data["label"].astype(int)
    data = data.drop_duplicates(subset="text")
    print("\nclass counts:\n", data["label"].value_counts().to_string())

    X = data["text"].astype(str).map(normalize)
    y = data["label"]
    X_tr, X_te, y_tr, y_te = train_test_split(
        X, y, test_size=0.2, stratify=y, random_state=42
    )

    model = Pipeline([
        ("tfidf", TfidfVectorizer(ngram_range=(1, 2), min_df=args.min_df,
                                  sublinear_tf=True, strip_accents="unicode")),
        ("clf", LogisticRegression(max_iter=2000, class_weight="balanced")),
    ])
    model.fit(X_tr, y_tr)

    pred = model.predict(X_te)
    print("\n=== TEST SET RESULTS (put these in your report) ===")
    print(classification_report(y_te, pred, target_names=["legit", "scam"], digits=3))
    print("confusion matrix [[TN FP] [FN TP]]:\n", confusion_matrix(y_te, pred))

    # Retrain on everything for the shipped model
    model.fit(X, y)
    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    joblib.dump(model, args.out)
    report = classification_report(y_te, pred, output_dict=True)
    with open(args.out.replace(".joblib", "_metrics.json"), "w") as f:
        json.dump(report, f, indent=2)
    print(f"\nsaved model -> {args.out}")


if __name__ == "__main__":
    main()
