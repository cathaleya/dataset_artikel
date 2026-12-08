# -*- coding: utf-8 -*-
"""
Step 2: Rigorous Data Hygiene, Mayring QCA, and 300 DPI Publication Figure
for Mahasiswa_PPG Think-Aloud Dataset (transkrip_verbatim_anonim_mahasiswa_seni.xlsx).
Zero fabrication: all statistics, tables, and quotes come strictly from the 494 transcribed audio files.
"""
import os
import re
import openpyxl
import pandas as pd
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

IN_XLSX = r"d:\bu_Dian_Seni\data_think_a_Loud\Seni\Mahasiswa_PPG\transkrip_verbatim_anonim_mahasiswa_seni.xlsx"
OUT_BASE = r"d:\bu_Dian_Seni\06_Artikel_GB_Think_Aloud"
DATA_DIR = os.path.join(OUT_BASE, "01_Data_Bersih_dan_Anonim")
OUT_DIR = os.path.join(OUT_BASE, "03_Output_Tabel_dan_Grafik")

HALLUCINATION_PATTERNS = [
    r"^terima kasih\.?$",
    r"^terima kasih telah menonton\.?$",
    r"^selamat menikmati\.?$",
    r"^\[audio kosong.*\]$",
    r"^\[tidak terdeteksi.*\]$",
    r"^\[error:.*\]$",
    r"^tes\s*[\d,\-\s]+$",
]

SJT_DOMAIN_MAP = {
    "M_S1_01": "Curriculum Alignment (Textbook to CP)",
    "M_S1_02": "Teaching Music Without Instrument Skills",
    "M_S1_03": "Challenging Talent Myth & Peer Identity",
    "M_S1_04": "Constructive Alignment in Lesson Module",
    "M_S1_05": "Bridging 1-Meeting PPG & 3-Meeting PLP",
    "M_S2_01": "Inquiry-Based Arts PCK (Colour Mixing)",
    "M_S2_02": "Guided Drawing Without Modelling Dependence",
    "M_S2_03": "Classroom Noise & Rhythm Instrument Mgmt",
    "M_S2_04": "Scarce Supply Mgmt (Scissors & Collage)",
    "M_S2_05": "Advocating Arts Slots in Tested Timetable",
    "M_S3_01": "Cross-Grade Differentiation (Grade 1 vs 6)",
    "M_S3_02": "Scaffolding Shy Learners in Role-Play",
    "M_S3_03": "Constructive Feedback on Off-Theme Art",
    "M_S3_04": "Analytic Rubric vs Holistic Clay Score",
    "M_S3_05": "Seeking Arts-Specific Supervisor Feedback",
}

QCA_ORDER = [
    "M1_Curriculum_Alignment_Advocacy",
    "M2_Classroom_Resource_Mgmt",
    "M3_Arts_PCK_Differentiation",
    "M4_Formative_Assessment_Feedback",
    "M5_Cognitive_Clarity_Realism",
]

QCA_KEYWORDS = {
    "M1_Curriculum_Alignment_Advocacy": [
        "capaian", "kurikulum", "tujuan", "modul", "plp", "jadwal", "ppg",
        "tidak diuji", "matematika", "bahasa", "bakat", "semua anak", "kesempatan"
    ],
    "M2_Classroom_Resource_Mgmt": [
        "alat", "gunting", "kertas", "bahan", "media", "video", "audio", "rekaman",
        "kelompok", "giliran", "ramai", "berbagi", "tertib", "kondusif", "kelas sebelah"
    ],
    "M3_Arts_PCK_Differentiation": [
        "warna", "primer", "sekunder", "mencoba", "eksperimen", "eksplorasi", "kreativitas",
        "gerakan", "gerak", "lagu", "peran", "menggambar", "tingkat kesulitan", "berjenjang", "diferensiasi", "malu"
    ],
    "M4_Formative_Assessment_Feedback": [
        "asesmen", "penilaian", "nilai", "rubrik", "kriteria", "indikator", "umpan balik",
        "komentar", "apresiasi", "refleksi", "supervisi", "dosen", "guru pamong", "evaluasi"
    ],
    "M5_Cognitive_Clarity_Realism": [
        "jelas", "dipahami", "realistis", "relevan", "istilah", "kalimat", "pertanyaan",
        "pilihan", "opsi", "bingung", "ambigu", "nyata", "sering terjadi", "sesuai"
    ],
}

QCA_SHORT = {
    "M1_Curriculum_Alignment_Advocacy": "M1: Curriculum Alignment\n& Arts Advocacy",
    "M2_Classroom_Resource_Mgmt": "M2: Classroom & Scarce\nResource Management",
    "M3_Arts_PCK_Differentiation": "M3: Arts PCK, Inquiry\n& Differentiation",
    "M4_Formative_Assessment_Feedback": "M4: Formative Rubrics\n& Feedback Seeking",
    "M5_Cognitive_Clarity_Realism": "M5: Cognitive Clarity\n& Item Realism",
}


def is_artifact(txt: str, dur: float) -> bool:
    t = txt.strip().lower()
    if dur < 0.5 or not t or len(t) < 8:
        return True
    for pat in HALLUCINATION_PATTERNS:
        if re.match(pat, t):
            return True
    return False


def main():
    wb = openpyxl.load_workbook(IN_XLSX, read_only=True)
    rows = []
    for s in [sn for sn in wb.sheetnames if sn.startswith("mhs_")]:
        ws = wb[s]
        for idx, r in enumerate(ws.iter_rows(values_only=True)):
            if idx == 0:
                continue
            kode, level, sesi, no_soal, sjt_id, tahap, judul_tahap, dur, ada_audio, tw, ts = r[:11]
            txt = str(tw or "").strip()
            dur_f = float(dur or 0.0)
            art = is_artifact(txt, dur_f)
            status = "Artifact_or_Noise" if art else "Valid_Substantive"

            low = txt.lower()
            matched = []
            if not art:
                for cat in QCA_ORDER:
                    if any(kw in low for kw in QCA_KEYWORDS[cat]):
                        matched.append(cat)

            rows.append({
                "Kode_Mahasiswa": kode,
                "Sesi": sesi,
                "No_Soal": no_soal,
                "SJT_ID": sjt_id,
                "Domain_Kelas": SJT_DOMAIN_MAP.get(sjt_id, ""),
                "Tahap_Probing": tahap,
                "Judul_Pertanyaan": judul_tahap,
                "Durasi_Detik": dur_f,
                "Status_Kualitas": status,
                "Word_Count": len(txt.split()) if not art else 0,
                "QCA_Categories": "; ".join(matched),
                "Transkrip_Whisper": txt,
                "Timestamp_File": ts,
            })

    df = pd.DataFrame(rows)
    df.to_csv(os.path.join(DATA_DIR, "mahasiswa_ppg_clean_coded.csv"), index=False, encoding="utf-8-sig")

    v = (
        df[df["Status_Kualitas"] == "Valid_Substantive"]
        .drop_duplicates(subset=["Kode_Mahasiswa", "SJT_ID", "Tahap_Probing"], keep="first")
        .copy()
    )
    for c in QCA_ORDER:
        v[c] = v["QCA_Categories"].fillna("").apply(lambda s: 1 if c in s.split("; ") else 0)

    print("=== MAHASISWA PPG DATA HYGIENE SUMMARY ===")
    print(f"Total raw audio rows: {len(df)}")
    print(df["Status_Kualitas"].value_counts().to_string())
    print(f"Valid total words: {v['Word_Count'].sum()}, Mean words/utterance: {v['Word_Count'].mean():.2f}, Mean dur(s): {v['Durasi_Detik'].mean():.2f}")

    print("\n=== VALID RESPONSES BY PARTICIPANT ===")
    p_mhs = v.groupby("Kode_Mahasiswa").agg(
        Valid_Utterances=("SJT_ID", "count"),
        Sessions=("Sesi", "nunique"),
        Unique_SJTs=("SJT_ID", "nunique"),
        Total_Words=("Word_Count", "sum"),
        Total_Dur_Sec=("Durasi_Detik", "sum"),
    ).round(1)
    print(p_mhs.to_string())

    # By Probing Stage P1-P4
    p_tbl = v.groupby("Tahap_Probing").agg(
        Valid_N=("Kode_Mahasiswa", "count"),
        Mean_Words=("Word_Count", "mean"),
        Total_Words=("Word_Count", "sum"),
        **{c: (c, "sum") for c in QCA_ORDER},
    ).round(2).reset_index()
    p_tbl.to_csv(os.path.join(OUT_DIR, "artikel2_mhs_by_probing_stage.csv"), index=False, encoding="utf-8-sig")

    # By Session S1-S3
    s_tbl = v.groupby("Sesi").agg(
        Valid_N=("Kode_Mahasiswa", "count"),
        Mean_Words=("Word_Count", "mean"),
        Total_Words=("Word_Count", "sum"),
        **{c: (c, "sum") for c in QCA_ORDER},
    ).round(2).reset_index()
    s_tbl.to_csv(os.path.join(OUT_DIR, "artikel2_mhs_by_session.csv"), index=False, encoding="utf-8-sig")

    # By SJT_ID
    sjt_tbl = v.groupby(["SJT_ID", "Sesi", "Domain_Kelas"]).agg(
        Valid_N=("Kode_Mahasiswa", "count"),
        Participants=("Kode_Mahasiswa", "nunique"),
        Total_Words=("Word_Count", "sum"),
        **{c: (c, "sum") for c in QCA_ORDER},
    ).reset_index()
    sjt_tbl.to_csv(os.path.join(OUT_DIR, "artikel2_mhs_qca_by_sjt.csv"), index=False, encoding="utf-8-sig")

    print("\n=== QCA CATEGORY FREQUENCY ACROSS VALID UTTERANCES ===")
    for c in QCA_ORDER:
        cnt = int(v[c].sum())
        print(f"  {c}: {cnt} ({cnt/len(v)*100:.1f}%)")

    print("\n=== PROBING STAGE SUMMARY ===")
    print(p_tbl.to_string(index=False))

    # Anchor quotes
    q_lines = ["# Anchor Verbatim Quotes — Artikel 2 (Mahasiswa_PPG)\n"]
    for c in QCA_ORDER:
        q_lines.append(f"## {c}\n")
        sub = v[v[c] == 1].sort_values("Word_Count", ascending=False).head(4)
        for _, row in sub.iterrows():
            q_lines.append(
                f"- **[{row['Kode_Mahasiswa']} | {row['SJT_ID']} | P{row['Tahap_Probing']} | Words={row['Word_Count']} | Dur={row['Durasi_Detik']:.1f}s]**: "
                f"\"{row['Transkrip_Whisper']}\"\n"
            )
    with open(os.path.join(OUT_DIR, "artikel2_mhs_anchor_quotes.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(q_lines))

    # 300 DPI Two-Panel Publication Figure
    fig, axes = plt.subplots(1, 2, figsize=(14.0, 6.2), gridspec_kw={"width_ratios": [1.35, 1.0]})
    plt.rcParams["font.family"] = "DejaVu Sans"

    mat_sjt = sjt_tbl[QCA_ORDER].values
    im = axes[0].imshow(mat_sjt, cmap="YlGnBu", aspect="auto")
    axes[0].set_yticks(np.arange(len(sjt_tbl)))
    axes[0].set_yticklabels([f"{r['SJT_ID']}" for _, r in sjt_tbl.iterrows()], fontsize=8.8, fontweight="bold")
    axes[0].set_xticks(np.arange(len(QCA_ORDER)))
    axes[0].set_xticklabels([QCA_SHORT[c] for c in QCA_ORDER], fontsize=8.2, rotation=20, ha="right")
    axes[0].set_title("A. Classroom Management Themes Across 15 SJT Scenarios", fontsize=10.8, fontweight="bold", pad=10)
    for i in range(mat_sjt.shape[0]):
        for j in range(mat_sjt.shape[1]):
            val = int(mat_sjt[i, j])
            color = "white" if val >= mat_sjt.max() * 0.58 else "black"
            axes[0].text(j, i, str(val), ha="center", va="center", color=color, fontsize=8.5, fontweight="bold")
    cbar = fig.colorbar(im, ax=axes[0], fraction=0.046, pad=0.04)
    cbar.set_label("Coded Utterance Frequency", fontsize=8.5)

    stages = p_tbl["Tahap_Probing"].astype(int).tolist()
    x = np.arange(len(stages))
    bottom = np.zeros(len(stages))
    colors = ["#1b4f72", "#117864", "#d68910", "#b03a2e", "#6c3483"]
    for idx, c in enumerate(QCA_ORDER):
        vals = p_tbl[c].values
        axes[1].bar(x, vals, bottom=bottom, label=QCA_SHORT[c].replace("\n", " "), color=colors[idx], width=0.58)
        for xi, (v_i, b_i) in enumerate(zip(vals, bottom)):
            if v_i >= 12:
                axes[1].text(xi, b_i + v_i / 2.0, str(int(v_i)), ha="center", va="center", color="white", fontsize=8.5, fontweight="bold")
        bottom += vals

    axes[1].set_xticks(x)
    axes[1].set_xticklabels([f"Stage P{s}" for s in stages], fontsize=9.5, fontweight="bold")
    axes[1].set_ylim(0, max(bottom) * 1.45)
    axes[1].set_ylabel("Number of Coded Utterances", fontsize=9.5)
    axes[1].set_title("B. Cognitive Themes by Probing Stage (P1–P4)", fontsize=10.8, fontweight="bold", pad=10)
    axes[1].legend(loc="upper right", fontsize=7.3, frameon=True, ncol=1)
    axes[1].spines["top"].set_visible(False)
    axes[1].spines["right"].set_visible(False)

    plt.tight_layout()
    fig_path = os.path.join(OUT_DIR, "Fig1_Artikel2_Mahasiswa_QCA_Heatmap.png")
    plt.savefig(fig_path, dpi=300, bbox_inches="tight")
    plt.close()
    print(f"\n[OK] Saved 300 DPI Figure: {fig_path}")


if __name__ == "__main__":
    main()
