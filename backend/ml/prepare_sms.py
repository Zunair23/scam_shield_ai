"""Convert the UCI 'SMS Spam Collection' file (tab-separated: label<TAB>text)
into data/text.csv.   python -m ml.prepare_sms path/to/SMSSpamCollection"""
import sys

import pandas as pd

src = sys.argv[1]
df = pd.read_csv(src, sep="\t", header=None, names=["label", "text"])
df["label"] = (df["label"].str.lower() == "spam").astype(int)
df[["text", "label"]].to_csv("data/text.csv", index=False)
print(f"wrote data/text.csv with {len(df)} rows")
