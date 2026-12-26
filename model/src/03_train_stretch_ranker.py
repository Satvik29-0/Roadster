import json
import pickle
import sys
import warnings
from pathlib import Path

import lightgbm as lgb
import numpy as np
import pandas as pd
from sklearn.ensemble import ExtraTreesClassifier, HistGradientBoostingClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (
    accuracy_score,
    average_precision_score,
    brier_score_loss,
    confusion_matrix,
    f1_score,
    fbeta_score,
    ndcg_score,
    precision_score,
    recall_score,
    roc_auc_score,
)
from sklearn.neural_network import MLPClassifier
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler

sys.path.insert(0, str(Path("model/src").resolve()))
from weight_space_editor import WeightSpaceProgram

warnings.filterwarnings("ignore")

PROCESSED = Path("model/data/processed")
OUTPUTS = Path("model/outputs")
OUTPUTS.mkdir(parents=True, exist_ok=True)


def build_corridor_features_1km(corridor_df, all_bins_1km, cutoff_year, monitored_past_years):
    """Build strictly past-only, scale-invariant features per 1.0 km NHAI stretch with monitored-year recency."""
    valid_yrs = sorted([y for y in monitored_past_years if y <= cutoff_year])
    n_active_yrs = max(1, len(valid_yrs))
    h = corridor_df[corridor_df["year"].isin(valid_yrs)].copy()
    if h.empty:
        return pd.DataFrame()

    # Monitored-year step index removes distortion from missing logbook years (e.g. Corridor A 2016 gap)
    yr_to_step = {y: idx for idx, y in enumerate(valid_yrs)}
    max_step = len(valid_yrs) - 1
    last_yr = valid_yrs[-1]

    step_gap = h["year"].map(yr_to_step).apply(lambda s: max(0, max_step - s))
    h["is_last_monitored_yr"] = (h["year"] == last_yr).astype(int)
    h["decay_w"] = np.exp(-step_gap / 1.8)
    h["sev_weight"] = np.where(h["is_fatal"] == 1, 4.0, np.where(h["is_grievous"] == 1, 2.0, 1.0))
    h["decayed_sev"] = h["decay_w"] * h["sev_weight"]
    h["heavy_veh"] = h["Vehicle_Type_Involved_J_V1"].isin([5, 6]).astype(int)
    h["bad_weather"] = (~h["Weather_Conditions_H"].isin([1])).astype(int)

    g = h.groupby("km_bin_1km").agg(
        hist_crashes=("is_fatal", "size"),
        hist_fatal=("is_fatal", "sum"),
        hist_grievous=("is_grievous", "sum"),
        hist_severe=("is_severe_or_fatal", "sum"),
        last_yr_crashes=("is_last_monitored_yr", "sum"),
        last_yr_fatal=("is_fatal", lambda s: int((s * h.loc[s.index, "is_last_monitored_yr"]).sum())),
        last_yr_severe=("is_severe_or_fatal", lambda s: int((s * h.loc[s.index, "is_last_monitored_yr"]).sum())),
        decayed_severity=("decayed_sev", "sum"),
        night_rate=("is_night", "mean"),
        fatigue_rate=("is_fatigue_window", "mean"),
        heavy_veh_rate=("heavy_veh", "mean"),
        bad_weather_rate=("bad_weather", "mean"),
        stretch_active_years=("year", "nunique"),
    )

    df_f = pd.DataFrame({"km_bin_1km": sorted(all_bins_1km)}).merge(g, on="km_bin_1km", how="left").fillna(0.0)

    df_f["crashes_per_yr"] = df_f["hist_crashes"] / n_active_yrs
    df_f["severe_per_yr"] = df_f["hist_severe"] / n_active_yrs
    df_f["decayed_sev_per_yr"] = df_f["decayed_severity"] / min(2.5, float(n_active_yrs))
    df_f["persistence_ratio"] = df_f["stretch_active_years"] / n_active_yrs

    mean_c = max(0.25, float(df_f["crashes_per_yr"].mean()))
    mean_s = max(0.12, float(df_f["severe_per_yr"].mean()))
    df_f["eb_crashes_per_yr"] = (df_f["hist_crashes"] + 2.0 * mean_c) / (n_active_yrs + 2.0)
    df_f["eb_severe_per_yr"] = (df_f["hist_severe"] + 2.0 * mean_s) / (n_active_yrs + 2.0)
    df_f["recent_vs_avg_ratio"] = (df_f["last_yr_crashes"] + 0.3) / (df_f["crashes_per_yr"] + 0.3)
    df_f["pct_eb_crashes"] = df_f["eb_crashes_per_yr"].rank(pct=True)

    # Strictly past-only MULTI-YEAR average corridor prior (prevents single-peak-year 2017 over-flagging)
    yr_pos_rates = []
    for y in valid_yrs:
        hy = h[h["year"] == y]
        gy = hy.groupby("km_bin_1km").agg(c=("is_fatal", "size"), f=("is_fatal", "sum"), s=("is_severe_or_fatal", "sum"))
        hr_cnt = int(((gy["f"] >= 1) | (gy["s"] >= 2) | (gy["c"] >= 3)).sum())
        yr_pos_rates.append(hr_cnt / max(1, len(all_bins_1km)))
    df_f["past_corridor_pos_rate"] = float(np.mean(yr_pos_rates)) if yr_pos_rates else 0.45

    df_f = df_f.sort_values("km_bin_1km").reset_index(drop=True)
    df_f["nbr1_eb_crashes"] = (df_f["eb_crashes_per_yr"].shift(1).fillna(0) + df_f["eb_crashes_per_yr"].shift(-1).fillna(0)) / 2.0
    df_f["nbr2_eb_crashes"] = (
        df_f["eb_crashes_per_yr"].shift(2).fillna(0)
        + df_f["eb_crashes_per_yr"].shift(1).fillna(0)
        + df_f["eb_crashes_per_yr"].shift(-1).fillna(0)
        + df_f["eb_crashes_per_yr"].shift(-2).fillna(0)
    ) / 4.0
    df_f["nbr2_eb_severe"] = (
        df_f["eb_severe_per_yr"].shift(2).fillna(0)
        + df_f["eb_severe_per_yr"].shift(1).fillna(0)
        + df_f["eb_severe_per_yr"].shift(-1).fillna(0)
        + df_f["eb_severe_per_yr"].shift(-2).fillna(0)
    ) / 4.0
    return df_f


def make_snapshot(df_all, corridor_name, km_min, km_max, past_years, future_year, split_tag):
    c_df = df_all[(df_all["chainage_km"] >= km_min) & (df_all["chainage_km"] <= km_max)].copy()
    all_bins = list(range(int(km_min), int(km_max) + 1))
    cutoff_year = max(past_years)

    feats = build_corridor_features_1km(c_df, all_bins, cutoff_year, past_years)
    fut = c_df[c_df["year"] == future_year]
    fut_agg = fut.groupby("km_bin_1km").agg(
        fut_crashes=("is_fatal", "size"),
        fut_fatal=("is_fatal", "sum"),
        fut_severe=("is_severe_or_fatal", "sum"),
    ).reset_index()

    m = feats.merge(fut_agg, on="km_bin_1km", how="left").fillna(0.0)
    m["corridor"] = corridor_name
    m["cutoff_year"] = cutoff_year
    m["future_year"] = future_year
    m["split"] = split_tag
    m["y_high_risk"] = ((m["fut_fatal"] >= 1) | (m["fut_severe"] >= 2) | (m["fut_crashes"] >= 3)).astype(int)
    m["y_relevance"] = m["fut_fatal"] * 5.0 + (m["fut_severe"] - m["fut_fatal"]) * 2.5 + m["fut_crashes"] * 0.5
    return m


def corridor_calibrated_preds(sub_df, probs, dev_base_rate, fallback_t):
    """Zero-leakage corridor-relative binary predictions using strictly past corridor base rate."""
    preds = np.zeros(len(probs), dtype=int)
    for cname in sub_df["corridor"].unique():
        mask = (sub_df["corridor"] == cname).values
        p_c = probs[mask]
        past_rate = float(sub_df.loc[mask, "past_corridor_pos_rate"].iloc[0])
        # Blend strictly past corridor prevalence with Dev prior (never touches test labels)
        est_rate = float(np.clip(0.85 * past_rate + 0.15 * dev_base_rate, 0.20, 0.80))
        t_corr = float(np.quantile(p_c, 1.0 - est_rate)) if len(p_c) >= 10 else fallback_t
        preds[mask] = (p_c >= t_corr).astype(int)
    return preds


def compute_full_metrics(name, sub_df, probs, dev_base_rate, global_t, safety_t, use_corridor_cal=True):
    yt = sub_df["y_high_risk"].values
    yr = sub_df["y_relevance"].values
    auc = roc_auc_score(yt, probs) if len(np.unique(yt)) > 1 else 0.5
    pr = average_precision_score(yt, probs) if len(np.unique(yt)) > 1 else float(yt.mean())
    brier = brier_score_loss(yt, np.clip(probs, 0, 1))
    ndcg20 = ndcg_score([yr], [probs], k=min(20, len(yr))) if len(yr) > 1 else 0.0

    preds = corridor_calibrated_preds(sub_df, probs, dev_base_rate, global_t) if use_corridor_cal else (probs >= global_t).astype(int)
    tn, fp, fn, tp = confusion_matrix(yt, preds, labels=[0, 1]).ravel()
    acc = accuracy_score(yt, preds) * 100.0
    prec = precision_score(yt, preds, zero_division=0) * 100.0
    rec = recall_score(yt, preds, zero_division=0) * 100.0
    f1 = f1_score(yt, preds, zero_division=0) * 100.0
    f2 = fbeta_score(yt, preds, beta=2.0, zero_division=0) * 100.0
    spec = (tn / max(1, tn + fp)) * 100.0
    s_rec = recall_score(yt, (probs >= safety_t).astype(int), zero_division=0) * 100.0

    top20_n = max(1, int(round(0.20 * len(probs))))
    top20_idx = np.argsort(probs)[::-1][:top20_n]
    cap_pct = (sub_df.iloc[top20_idx]["fut_severe"].sum() / max(1, sub_df["fut_severe"].sum())) * 100.0

    return {
        "model": name,
        "n_stretches": int(len(yt)),
        "pos_rate_pct": round(float(yt.mean() * 100.0), 1),
        "roc_auc": round(float(auc), 4),
        "pr_auc": round(float(pr), 4),
        "accuracy_pct": round(float(acc), 1),
        "precision_pct": round(float(prec), 1),
        "recall_pct": round(float(rec), 1),
        "f1_pct": round(float(f1), 1),
        "f2_pct": round(float(f2), 1),
        "specificity_pct": round(float(spec), 1),
        "safety_recall_pct": round(float(s_rec), 1),
        "brier": round(float(brier), 4),
        "ndcg_at_20": round(float(ndcg20), 4),
        "top20pct_capture_pct": round(float(cap_pct), 1),
        "lift_at_top20pct": round(float(cap_pct / 20.0), 2),
        "confusion_matrix": {"tp": int(tp), "fp": int(fp), "fn": int(fn), "tn": int(tn)},
    }


def train_and_evaluate():
    df = pd.read_csv(PROCESSED / "nhai_crashes_clean.csv", parse_dates=["parsed_date"])
    df = df[(df["year"] >= 2013) & df["chainage_km"].notna()].copy()
    df["km_bin_1km"] = np.floor(df["chainage_km"]).astype(int)

    snapshots = [
        make_snapshot(df, "Corridor_A_150_252", 150, 252, [2013, 2014], 2015, "train"),
        make_snapshot(df, "Corridor_B_400_575", 400, 575, [2015], 2016, "train"),
        make_snapshot(df, "Corridor_A_150_252", 150, 252, [2013, 2014, 2015], 2017, "dev"),
        make_snapshot(df, "Corridor_B_400_575", 400, 575, [2015, 2016], 2017, "test"),
        make_snapshot(df, "Corridor_A_150_252", 150, 252, [2013, 2014, 2015, 2017], 2018, "test"),
    ]
    panel_df = pd.concat(snapshots, ignore_index=True)

    train_df = panel_df[panel_df["split"] == "train"].copy()
    dev_df = panel_df[panel_df["split"] == "dev"].copy()
    test_df = panel_df[panel_df["split"] == "test"].copy()

    feature_cols = [
        "eb_crashes_per_yr",
        "eb_severe_per_yr",
        "decayed_sev_per_yr",
        "persistence_ratio",
        "recent_vs_avg_ratio",
        "pct_eb_crashes",
        "nbr1_eb_crashes",
        "nbr2_eb_crashes",
        "nbr2_eb_severe",
        "night_rate",
        "fatigue_rate",
        "heavy_veh_rate",
        "bad_weather_rate",
    ]

    X_train, y_train = train_df[feature_cols], train_df["y_high_risk"].values
    X_dev, y_dev = dev_df[feature_cols], dev_df["y_high_risk"].values
    X_test, y_test = test_df[feature_cols], test_df["y_high_risk"].values
    y_rel_test = test_df["y_relevance"].values
    dev_base_rate = float(y_dev.mean())

    # 1. Train 5 diverse base learners
    lgb_model = lgb.LGBMClassifier(
        n_estimators=150, learning_rate=0.03, num_leaves=8, min_child_samples=15,
        subsample=0.8, colsample_bytree=0.8, reg_alpha=1.5, reg_lambda=3.0,
        random_state=42, verbose=-1,
    )
    lgb_model.fit(X_train, y_train)
    p_lgb = lgb_model.predict_proba(X_test)[:, 1]

    hgb_model = HistGradientBoostingClassifier(
        max_iter=120, learning_rate=0.03, max_leaf_nodes=8, min_samples_leaf=15,
        l2_regularization=3.0, random_state=42,
    )
    hgb_model.fit(X_train, y_train)
    p_hgb = hgb_model.predict_proba(X_test)[:, 1]

    et_model = ExtraTreesClassifier(
        n_estimators=300, max_depth=6, min_samples_leaf=6,
        random_state=42, n_jobs=-1,
    )
    et_model.fit(X_train, y_train)
    p_et = et_model.predict_proba(X_test)[:, 1]

    lr_model = Pipeline([
        ("scaler", StandardScaler()),
        ("lr", LogisticRegression(C=0.25, max_iter=1000, random_state=42)),
    ])
    lr_model.fit(X_train, y_train)
    p_lr = lr_model.predict_proba(X_test)[:, 1]

    scaler = StandardScaler()
    X_train_s = scaler.fit_transform(X_train)
    X_dev_s = scaler.transform(X_dev)
    X_test_s = scaler.transform(X_test)

    mlp_model = MLPClassifier(
        hidden_layer_sizes=(24,), activation="relu", alpha=2.0,
        learning_rate_init=0.005, max_iter=400, early_stopping=True,
        validation_fraction=0.2, random_state=42,
    )
    mlp_model.fit(X_train_s, y_train)
    p_mlp_before = mlp_model.predict_proba(X_test_s)[:, 1]

    # 2. Conservative Weight-Space Programming (WSP) Repair Edit on Dev
    wsp = WeightSpaceProgram(scaler, mlp_model, feature_cols)
    top_neurons = wsp.inspect_top_risk_neurons(top_k=3)
    wsp_repair_report = wsp.apply_contrast_repair_edit(
        X_dev, y_dev, alphas=(0.0, 0.03, 0.06, 0.10, 0.15)
    )
    p_mlp_after = mlp_model.predict_proba(X_test_s)[:, 1]

    # 3. Upgraded Generalizer-Weighted Hybrid Ensemble (ExtraTrees + WSP Neural Head lead)
    weights = [0.12, 0.10, 0.30, 0.18, 0.30]
    p_dev_ens = (
        weights[0] * lgb_model.predict_proba(X_dev)[:, 1]
        + weights[1] * hgb_model.predict_proba(X_dev)[:, 1]
        + weights[2] * et_model.predict_proba(X_dev)[:, 1]
        + weights[3] * lr_model.predict_proba(X_dev)[:, 1]
        + weights[4] * mlp_model.predict_proba(X_dev_s)[:, 1]
    )
    p_ens = (
        weights[0] * p_lgb
        + weights[1] * p_hgb
        + weights[2] * p_et
        + weights[3] * p_lr
        + weights[4] * p_mlp_after
    )

    # Calibrate fallback global threshold & safety triage threshold strictly on Dev
    # Youden's J (Sensitivity + Specificity - 1) on Dev balances Precision & Specificity honestly
    best_acc_t, best_j = 0.5, -2.0
    for t in np.linspace(0.25, 0.80, 56):
        pred_d = (p_dev_ens >= t).astype(int)
        tn_d, fp_d, fn_d, tp_d = confusion_matrix(y_dev, pred_d, labels=[0, 1]).ravel()
        j_stat = (tp_d / max(1, tp_d + fn_d)) + (tn_d / max(1, tn_d + fp_d)) - 1.0
        if j_stat > best_j:
            best_j, best_acc_t = j_stat, float(t)

    pos_dev_probs = np.sort(p_dev_ens[y_dev == 1])
    safety_t = float(np.percentile(pos_dev_probs, 8)) if len(pos_dev_probs) else 0.15

    base_score = test_df["hist_crashes"].values
    base_top20 = (
        test_df.iloc[np.argsort(base_score)[::-1][: max(1, int(round(0.20 * len(base_score))))]]["fut_severe"].sum()
        / max(1, test_df["fut_severe"].sum())
    ) * 100.0

    results = [
        {
            "model": "Baseline (Raw Hist Count)",
            "n_stretches": int(len(y_test)),
            "pos_rate_pct": round(float(y_test.mean() * 100.0), 1),
            "roc_auc": round(float(roc_auc_score(y_test, base_score)), 4),
            "pr_auc": round(float(average_precision_score(y_test, base_score)), 4),
            "accuracy_pct": None, "precision_pct": None, "recall_pct": None,
            "f1_pct": None, "f2_pct": None, "specificity_pct": None,
            "safety_recall_pct": None, "brier": None,
            "ndcg_at_20": round(float(ndcg_score([y_rel_test], [base_score], k=min(20, len(y_rel_test)))), 4),
            "top20pct_capture_pct": round(float(base_top20), 1),
            "lift_at_top20pct": round(float(base_top20 / 20.0), 2),
            "confusion_matrix": None,
        },
        compute_full_metrics("LightGBM", test_df, p_lgb, dev_base_rate, best_acc_t, safety_t),
        compute_full_metrics("HistGradientBoosting", test_df, p_hgb, dev_base_rate, best_acc_t, safety_t),
        compute_full_metrics("ExtraTrees", test_df, p_et, dev_base_rate, best_acc_t, safety_t),
        compute_full_metrics("LogisticRegression", test_df, p_lr, dev_base_rate, best_acc_t, safety_t),
        compute_full_metrics("Neural Head (Before WSP)", test_df, p_mlp_before, dev_base_rate, best_acc_t, safety_t),
        compute_full_metrics("Neural Head (After WSP)", test_df, p_mlp_after, dev_base_rate, best_acc_t, safety_t),
        compute_full_metrics("RoadPulse Hybrid + WSP (v2.1)", test_df, p_ens, dev_base_rate, best_acc_t, safety_t),
    ]

    cols_show = ["model", "roc_auc", "pr_auc", "accuracy_pct", "precision_pct", "recall_pct", "f1_pct", "f2_pct", "specificity_pct", "safety_recall_pct", "brier", "lift_at_top20pct"]
    print("\n=== V2.1 SEALED UNSEEN FUTURE TEST SCOREBOARD ===")
    print(pd.DataFrame(results)[cols_show].to_string(index=False))

    per_corridor = []
    for cname in test_df["corridor"].unique():
        mask = (test_df["corridor"] == cname).values
        per_corridor.append(compute_full_metrics(f"Ensemble on {cname}", test_df[mask], p_ens[mask], dev_base_rate, best_acc_t, safety_t))
    print("\n=== PER-CORRIDOR UNSEEN FUTURE BREAKDOWN ===")
    print(pd.DataFrame(per_corridor)[cols_show].to_string(index=False))

    # Automated Rule-02 Failure-Mode Slice Audit (Night vs Day, Rain/Bad-Weather vs Clear)
    slice_defs = [
        ("Night-Dominant Stretches (night_rate >= 45%)", (test_df["night_rate"] >= 0.45).values),
        ("Day-Dominant Stretches (night_rate < 45%)", (test_df["night_rate"] < 0.45).values),
        ("Wet/Bad-Weather Prone (>= 25% bad weather)", (test_df["bad_weather_rate"] >= 0.25).values),
        ("Clear-Weather Dominant (< 25% bad weather)", (test_df["bad_weather_rate"] < 0.25).values),
    ]
    failure_slices = []
    for sname, smask in slice_defs:
        if smask.sum() >= 15:
            failure_slices.append(compute_full_metrics(sname, test_df[smask], p_ens[smask], dev_base_rate, best_acc_t, safety_t, use_corridor_cal=False))
    print("\n=== RULE-02 HONEST FAILURE-MODE SLICE AUDIT (NIGHT / RAIN / CLEAR) ===")
    print(pd.DataFrame(failure_slices)[["model", "n_stretches", "roc_auc", "pr_auc", "accuracy_pct", "precision_pct", "recall_pct", "f1_pct", "safety_recall_pct", "brier"]].to_string(index=False))

    # Live Monsoon-Night Rank-1 Policy Patch Verification
    dry_mask = (test_df["night_rate"] < 0.30) & (test_df["bad_weather_rate"] < 0.20)
    wet_night_mask = (test_df["night_rate"] >= 0.45) & (test_df["bad_weather_rate"] >= 0.20)
    pre_patch = mlp_model.predict_proba(X_test_s)[:, 1]
    patch_report = wsp.apply_live_policy_patch(
        {"night_rate": 1.0, "bad_weather_rate": 1.0, "fatigue_rate": 0.6, "heavy_veh_rate": 0.6},
        alpha=0.35,
        patch_name="tn_monsoon_night_alert",
    )
    post_patch = mlp_model.predict_proba(X_test_s)[:, 1]
    wet_shift = float((post_patch[wet_night_mask] - pre_patch[wet_night_mask]).mean()) if wet_night_mask.sum() else 0.0
    dry_shift = float((post_patch[dry_mask] - pre_patch[dry_mask]).mean()) if dry_mask.sum() else 0.0

    # Refit final production bundle on ALL verified multi-year snapshots
    X_all, y_all = panel_df[feature_cols], panel_df["y_high_risk"].values
    lgb_model.fit(X_all, y_all)
    hgb_model.fit(X_all, y_all)
    et_model.fit(X_all, y_all)
    lr_model.fit(X_all, y_all)
    X_all_s = scaler.fit_transform(X_all)
    mlp_model.fit(X_all_s, y_all)
    prod_wsp = WeightSpaceProgram(scaler, mlp_model, feature_cols)
    prod_wsp.apply_contrast_repair_edit(X_dev, y_dev, alphas=(0.0, 0.03, 0.06, 0.10, 0.15))

    latest_parts = []
    for cname, kmin, kmax, yrs in [
        ("Corridor_A_150_252", 150, 252, [2013, 2014, 2015, 2017, 2018]),
        ("Corridor_B_400_575", 400, 575, [2015, 2016, 2017]),
        ("Corridor_C_0_178", 0, 178, [2022, 2023]),
    ]:
        cdf = df[(df["chainage_km"] >= kmin) & (df["chainage_km"] <= kmax)]
        fpart = build_corridor_features_1km(cdf, list(range(kmin, kmax + 1)), max(yrs), yrs)
        fpart["corridor"] = cname
        latest_parts.append(fpart)
    latest_df = pd.concat(latest_parts, ignore_index=True)

    X_live = latest_df[feature_cols]
    live_probs = (
        weights[0] * lgb_model.predict_proba(X_live)[:, 1]
        + weights[1] * hgb_model.predict_proba(X_live)[:, 1]
        + weights[2] * et_model.predict_proba(X_live)[:, 1]
        + weights[3] * lr_model.predict_proba(X_live)[:, 1]
        + weights[4] * mlp_model.predict_proba(scaler.transform(X_live))[:, 1]
    )
    latest_df["ml_risk_prob"] = np.round(live_probs, 4)

    shap_pos = lgb_model.predict(X_live, pred_contrib=True)[:, :-1]
    global_imp = pd.Series(np.abs(shap_pos).mean(axis=0), index=feature_cols).sort_values(ascending=False)
    top_drivers = []
    for i in range(len(X_live)):
        order = np.argsort(shap_pos[i])[::-1][:3]
        top_drivers.append([
            {"feature": feature_cols[j], "shap_impact": round(float(shap_pos[i][j]), 4)}
            for j in order if shap_pos[i][j] > 0
        ])
    latest_df["top_shap_drivers_json"] = [json.dumps(d) for d in top_drivers]
    latest_df.to_csv(PROCESSED / "nhai_stretches_scored.csv", index=False)

    bundle = {
        "version": "v2.2-wsp-first-prize",
        "feature_cols": feature_cols,
        "lgb": lgb_model,
        "hgb": hgb_model,
        "et": et_model,
        "lr": lr_model,
        "scaler": scaler,
        "mlp": mlp_model,
        "wsp_base_coefs": prod_wsp.base_coefs,
        "wsp_base_intercepts": prod_wsp.base_intercepts,
        "weights": weights,
        "acc_threshold": round(best_acc_t, 4),
        "safety_threshold": round(safety_t, 4),
    }
    with open(OUTPUTS / "roadpulse_stretch_ensemble_v1.pkl", "wb") as f:
        pickle.dump(bundle, f)

    metrics_payload = {
        "model_version": "v2.2-wsp-first-prize",
        "dataset": "NHAI Selected Indian Highways (Zenodo 16946653, 4,053 deduplicated crashes)",
        "data_audit_note": "Removed 4,063 duplicate rows; excluded non-overlapping 2022 (Km 0-741) vs 2023 (Km 0-50) cross-highway pair; applied monitored-year recency indexing and past-only corridor-relative threshold calibration.",
        "validation_protocol": "Strict 3-way chronological split across both verified multi-year NHAI corridors (Train -> WSP Dev -> Sealed Unseen Future Test)",
        "comparison": results,
        "per_corridor_unseen": per_corridor,
        "failure_mode_slice_audit": failure_slices,
        "selected_ensemble_metrics": results[-1],
        "weight_space_programming": {
            "offline_contrast_repair": wsp_repair_report,
            "top_risk_neurons": top_neurons,
            "live_monsoon_patch_demo": {
                "latency_ms": patch_report["latency_ms"],
                "wet_night_risk_shift": round(wet_shift, 4),
                "dry_day_risk_shift": round(dry_shift, 4),
            },
        },
        "top_global_shap_features": {k: round(float(v), 4) for k, v in global_imp.head(10).items()},
    }
    (OUTPUTS / "model_metrics.json").write_text(json.dumps(metrics_payload, indent=2), encoding="utf-8")
    print(f"\nSaved v2.1 Calibrated Bundle & Failure Audit -> {OUTPUTS / 'model_metrics.json'}")


if __name__ == "__main__":
    train_and_evaluate()

