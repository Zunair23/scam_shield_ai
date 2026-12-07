"""Train the suspicious-LINK model.

    python -m ml.train_url --data data/urls.csv

CSV format: columns  url,label   (label: 1 = phishing/malicious, 0 = legitimate)
"""
import argparse
import json
import os

import joblib
import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.feature_extraction import DictVectorizer
from sklearn.metrics import classification_report, confusion_matrix
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline

from app.ml_features import url_features


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--data", nargs="+", required=True)
    ap.add_argument("--out", default="models/url_model.joblib")
    args = ap.parse_args()

    data = pd.concat([pd.read_csv(p)[["url", "label"]] for p in args.data],
                     ignore_index=True).dropna().drop_duplicates(subset="url")
    data["label"] = data["label"].astype(int)
    print("class counts:\n", data["label"].value_counts().to_string())

    feats = [url_features(str(u)) for u in data["url"]]
    y = data["label"]
    X_tr, X_te, y_tr, y_te = train_test_split(
        feats, y, test_size=0.2, stratify=y, random_state=42
    )

    model = Pipeline([
        ("vec", DictVectorizer(sparse=False)),
        ("clf", RandomForestClassifier(n_estimators=300, class_weight="balanced",
                                       random_state=42, n_jobs=-1)),
    ])
    model.fit(X_tr, y_tr)
    pred = model.predict(X_te)
    print("\n=== TEST SET RESULTS (put these in your report) ===")
    print(classification_report(y_te, pred, target_names=["legit", "phishing"], digits=3))
    print("confusion matrix [[TN FP] [FN TP]]:\n", confusion_matrix(y_te, pred))

    model.fit(feats, y)
    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    joblib.dump(model, args.out)
    with open(args.out.replace(".joblib", "_metrics.json"), "w") as f:
        json.dump(classification_report(y_te, pred, output_dict=True), f, indent=2)
    print(f"\nsaved model -> {args.out}")


if __name__ == "__main__":
    main()
