# Datasets (this is what makes the model learn)

The two `toy_*_DO_NOT_USE_FOR_REPORT.csv` files are tiny invented samples only to
prove the scripts run. Never report results from them.

## 1. Text / email model  ->  data/text.csv   (columns: text,label  1=scam 0=legit)
| Source | How |
|---|---|
| UCI SMS Spam Collection | download, then `python -m ml.prepare_sms path/to/SMSSpamCollection` |
| Phishing email datasets (Kaggle: search "phishing email dataset", Enron-Spam, SpamAssassin) | export to CSV with text,label columns |
| YOUR OWN local messages (most valuable) | save to data/local.csv: 100+ real scams AND 100+ real legitimate bank/wallet/courier alerts, personal details removed |

Include plenty of LEGITIMATE bank/wallet/OTP/delivery messages, otherwise the model
will flag real alerts as scams.

## 2. Link model  ->  data/urls.csv   (columns: url,label  1=phishing 0=legit)
- Phishing URLs: PhishTank or OpenPhish feeds (free downloads)
- Legit URLs: Tranco top-sites list (add https:// in front)
- Use roughly equal numbers of both.

## 3. Train
    cd backend
    python -m ml.train_text --data data/text.csv data/local.csv
    python -m ml.train_url  --data data/urls.csv
Models are saved in models/. Restart the server (or POST /reload-models).
The printed precision / recall / F1 and confusion matrix go in your report.

## 4. Keep learning
When the app misses a scam, add that message to data/local.csv (label 1) or to
data/feedback.csv via POST /feedback, then retrain:
    python -m ml.train_text --data data/text.csv data/local.csv --extra data/feedback.csv
