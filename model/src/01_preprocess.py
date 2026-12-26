import json
import re
from pathlib import Path
import numpy as np
import pandas as pd

RAW = Path("model/data/raw")
PROCESSED = Path("model/data/processed")
PROCESSED.mkdir(parents=True, exist_ok=True)


def parse_hour(val):
    if pd.isna(val):
        return np.nan
    s = str(val).strip().upper()
    m = re.search(r"(\d{1,2})\s*[:.]\s*(\d{2})", s)
    if m:
        h = int(m.group(1))
        if "PM" in s and h < 12:
            h += 12
        elif "AM" in s and h == 12:
            h = 0
        return h if 0 <= h <= 23 else np.nan
    m2 = re.search(r"(\d{1,2})", s)
    if m2:
        h = int(m2.group(1))
        return h if 0 <= h <= 23 else np.nan
    return np.nan


def parse_chainage_km(val):
    if pd.isna(val):
        return np.nan
    s = str(val).strip().replace("+", ".")
    m = re.search(r"(\d+(?:\.\d+)?)", s)
    return float(m.group(1)) if m else np.nan


def clean_nhai_crashes():
    src = RAW / "nhai_indian_highways_accidents.csv"
    df = pd.read_csv(src, low_memory=False)
    df.columns = [c.strip() for c in df.columns]
    for col in df.select_dtypes(include="object").columns:
        df[col] = df[col].astype(str).str.strip().replace({"nan": np.nan, "None": np.nan, "": np.nan})

    raw_rows = len(df)
    df = df.drop_duplicates().reset_index(drop=True)
    unique_rows = len(df)

    # Parse date, hour, night/fatigue windows, and 500m chainage bins
    df["parsed_date"] = pd.to_datetime(df["Date"], errors="coerce", dayfirst=True)
    df["year"] = df["parsed_date"].dt.year
    df["month"] = df["parsed_date"].dt.month
    df["hour"] = df["Time_of_Accident"].apply(parse_hour)
    df["is_night"] = df["hour"].apply(lambda h: int(h >= 19 or h < 6) if pd.notna(h) else 0)
    df["is_fatigue_window"] = df["hour"].apply(lambda h: int(0 <= h < 5) if pd.notna(h) else 0)

    df["chainage_km"] = df["Accident_Location_A_Chainage_km"].apply(parse_chainage_km)
    df["km_bin_500m"] = (df["chainage_km"] * 2.0).round() / 2.0

    # Standardize severity flags (handles both text labels and MoRTH numeric codes)
    sev_str = df["Accident_Severity_C"].astype(str).str.lower()
    df["is_fatal"] = (sev_str.str.contains("fatal") | sev_str.isin(["1", "1.0"])).astype(int)
    df["is_grievous"] = (
        sev_str.str.contains("grievous|serious|major") | sev_str.isin(["2", "2.0"])
    ).astype(int)
    df["is_severe_or_fatal"] = ((df["is_fatal"] == 1) | (df["is_grievous"] == 1)).astype(int)

    out_csv = PROCESSED / "nhai_crashes_clean.csv"
    df.to_csv(out_csv, index=False)

    print("=== STEP 2A: NHAI CRASH CLEANING REPORT ===")
    print(f"Raw rows: {raw_rows} | Unique rows: {unique_rows} | Duplicates removed: {raw_rows - unique_rows}")
    print(f"Date range: {df['parsed_date'].min()} to {df['parsed_date'].max()}")
    print(f"Valid hour parsed: {df['hour'].notna().sum()}/{unique_rows} | Valid chainage: {df['chainage_km'].notna().sum()}/{unique_rows}")
    print(f"Fatal: {df['is_fatal'].sum()} | Grievous: {df['is_grievous'].sum()} | Night crashes: {df['is_night'].sum()}")

    profile_cols = [
        "Accident_Location_A",
        "Accident_Severity_C",
        "Causes_D",
        "Road_Feature_E",
        "Road_Condition_F",
        "Weather_Conditions_H",
        "Vehicle_Type_Involved_J_V1",
    ]
    print("\n--- Top Values Per Column (for Step 3 SHAP mapping) ---")
    for col in profile_cols:
        if col in df.columns:
            vc = df[col].value_counts(dropna=False).head(6).to_dict()
            print(f"{col}: {vc}")


def build_morth_benchmarks():
    benchmarks = {}
    files = {
        "nh_accidents": "morth_nh_accidents.csv",
        "nh_killed": "morth_nh_killed.csv",
        "severity": "morth_severity.csv",
        "accident_types": "morth_accident_types.csv",
    }
    for key, fname in files.items():
        path = RAW / fname
        if not path.exists():
            continue
        mdf = pd.read_csv(path)
        mdf.columns = [c.strip() for c in mdf.columns]
        state_col = next((c for c in mdf.columns if "state" in c.lower()), mdf.columns[1])
        tn_rows = mdf[mdf[state_col].astype(str).str.contains("Tamil Nadu", case=False, na=False)]
        tot_rows = mdf[mdf[state_col].astype(str).str.contains("Total|All India", case=False, na=False)]
        benchmarks[key] = {
            "columns": list(mdf.columns),
            "tamil_nadu": tn_rows.to_dict(orient="records"),
            "all_india": tot_rows.to_dict(orient="records"),
        }

    out_json = PROCESSED / "morth_benchmarks.json"
    out_json.write_text(json.dumps(benchmarks, indent=2), encoding="utf-8")
    print(f"\nSaved MoRTH 2024 benchmarks -> {out_json}")
    if "nh_accidents" in benchmarks and benchmarks["nh_accidents"]["tamil_nadu"]:
        print("Tamil Nadu NH Accidents (MoRTH 2024):", benchmarks["nh_accidents"]["tamil_nadu"][0])
    if "nh_killed" in benchmarks and benchmarks["nh_killed"]["tamil_nadu"]:
        print("Tamil Nadu NH Killed (MoRTH 2024):", benchmarks["nh_killed"]["tamil_nadu"][0])


if __name__ == "__main__":
    clean_nhai_crashes()
    build_morth_benchmarks()
