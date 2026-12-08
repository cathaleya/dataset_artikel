# Supplementary Material: Psychometric Validation, Sensitivity Cluster Solutions, and Full 30-Item Bilingual Instrument

## Table S1
*Ordinal WLSMV Confirmatory Factor Analysis, 1-Factor vs. 3-Factor Comparisons, and Harman Single-Factor CFA (N = 330)*

| Model | χ² (scaled) | df | CFI (scaled) | TLI (scaled) | RMSEA (scaled) [90% CI Upper] | SRMR | Δχ² (df = 3) vs. 1-Factor |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Scale X: 3-Factor (Aff, Cog, Risk) | 167.34 | 32 | 0.950 | 0.930 | 0.113 [0.097, 0.131] | 0.075 | 30.67*** |
| Scale Z: 3-Factor (Conv, Val, Mod) | 138.39 | 32 | 0.987 | 0.982 | 0.100 [0.084, 0.118] | 0.036 | 89.49*** |
| Scale Y: 3-Factor (Cop, Dom, Civ) | 120.90 | 32 | 0.983 | 0.976 | 0.092 [0.075, 0.110] | 0.046 | 109.30*** |
| Combined 30-Item 1-Factor (Harman CFA) | 2847.11 | 405 | 0.816 | 0.802 | 0.135 [—] | 0.139 | — |

*Note.* Estimated in `lavaan` using `WLSMV` on polychoric correlations; `*** p < .001`. Largest modification indices (MI): `X` (`X3 ~~ X5`, MI = `44.82`; `Aff =~ X5`, MI = `32.40`); `Z` (`Conv =~ Z4`, MI = `38.40`; `Mod =~ Z4`, MI = `34.94`); `Y` (`Y5 ~~ Y6`, MI = `9.35`).

---

## Table S2
*Standardized Factor Loadings, AVE, McDonald's Omega (ω), and HTMT Discriminant Validity (N = 330)*

| Scale / Sub-Dimension | Items | Loading Range | AVE | ω (`compRelSEM`) | HTMT Range |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Scale X: Eco-Anxiety and Risk** | | **[0.542, 0.853]** | | | **0.867–0.993** |
| — Affective Distress (`Aff`) | X1–X4 | | 0.653 | 0.805 | |
| — Cognitive Concern (`Cog`) | X5–X7 | | 0.602 | 0.762 | |
| — Risk Severity (`Rsk`) | X8–X10 | | 0.514 | 0.624 | |
| **Scale Z: Family Support** | | **[0.830, 0.908]** | | | **0.705–0.902** |
| — Conversation Orientation (`Conv`) | Z1–Z3 | | 0.723 | 0.828 | |
| — Emotional Validation (`Val`) | Z4–Z7 | | 0.740 | 0.862 | |
| — Green Modeling (`Mod`) | Z8–Z10 | | 0.782 | 0.842 | |
| **Scale Y: Eco-Coping & Action** | | **[0.618, 0.949]** | | | **0.692–0.833** |
| — Solution-Focused Coping (`Cop`) | Y1–Y3 | | 0.748 | 0.797 | |
| — Domestic Behavior (`Dom`) | Y4–Y7 | | 0.652 | 0.823 | |
| — Civic Action (`Civ`) | Y8–Y10 | | 0.620 | 0.742 | |

*Note.* Because `HTMT` values for `X` (`0.867–0.993`) and `Conv–Val` (`0.902`) / `Val–Mod` (`0.873`) exceed `0.85`, `X` is analyzed as a unidimensional composite and the `Z` sub-dimensions are interpreted as closely related conceptual facets.

---

## Table S3
*Multi-Group Measurement Invariance Between PKK (n = 209) and Non-PKK (n = 121) Students (MLR)*

| Scale | Configural CFI (RMSEA) | Metric CFI (RMSEA) | Scalar CFI (RMSEA) | Max |ΔCFI| | Max |ΔRMSEA| |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **MLR (4-Category)** | | | | | |
| Scale X (Eco-Anxiety) | 0.886 (0.114) | 0.888 (0.107) | 0.886 (0.103) | 0.002 | 0.007 |
| Scale Z (Family Support) | 0.977 (0.067) | 0.977 (0.064) | 0.975 (0.062) | 0.002 | 0.003 |
| Scale Y (Eco-Coping) | 0.970 (0.064) | 0.968 (0.064) | 0.967 (0.061) | 0.002 | 0.003 |
| **WLSMV (3-Category, 3+4 Collapsed)** | | | | | |
| Scale X (Eco-Anxiety) | 0.954 (0.111) | 0.963 (0.094) | 0.957 (0.102) | 0.009 | 0.017 |
| Scale Z (Family Support) | 0.982 (0.117) | 0.983 (0.110) | 0.982 (0.111) | 0.001 | 0.007 |
| Scale Y (Eco-Coping) | 0.983 (0.091) | 0.983 (0.087) | 0.983 (0.086) | 0.000 | 0.004 |

*Note.* `MLR` was used for the full 4-category model because `X1` had zero observations in category `4` in the non-PKK group; `WLSMV` was re-estimated across all three scales after collapsing categories `3` and `4`.

---

## Table S4
*Alternative K = 2 and K = 4 Six-Dimension K-Means Cluster Profiles (N = 330)*

| Solution / Cluster | n | Z_conv | Z_val | Z_mod | Y_cop | Y_dom | Y_civ |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **K = 2: Low Profile** | 145 | 1.409 | 1.341 | 1.301 | 1.225 | 1.259 | 1.579 |
| **K = 2: Moderate-High Profile** | 185 | 2.160 | 2.119 | 2.099 | 1.957 | 1.922 | 2.240 |
| **K = 4: Low-Resource** | 101 | 1.208 | 1.134 | 1.139 | 1.182 | 1.245 | 1.485 |
| **K = 4: Supported-Inactive** | 67 | 2.055 | 2.000 | 1.886 | 1.388 | 1.343 | 1.761 |
| **K = 4: Moderate-Active** | 124 | 1.906 | 1.913 | 1.925 | 1.989 | 1.925 | 2.263 |
| **K = 4: High-Active** | 38 | 2.842 | 2.651 | 2.649 | 2.123 | 2.197 | 2.491 |

*Note.* A 4-dimension K-means sensitivity analysis (`Z_mean` + `Y_cop`, `Y_dom`, `Y_civ`, `K = 3`) yielded `ARI = 0.331` against the 6-dimension `K = 3` solution (all `46` High-Support Active cases clustered together identically).

---

## Appendix A: Full 30-Item Bilingual Instrument (Indonesian Original and English Translation)

**Scale Anchors (4-Point Even-Numbered Ordinal Scale Without a Midpoint):**  
`1 = Sangat Tidak Setuju` (Strongly Disagree) | `2 = Tidak Setuju` (Disagree) | `3 = Setuju` (Agree) | `4 = Sangat Setuju` (Strongly Agree)

### Construct X: Eco-Anxiety and Risk Perception (10 Items)

| Item | Facet | Indonesian Item (Administered) | English Translation |
| :--- | :--- | :--- | :--- |
| X1 | Affective | Berita mengenai pemanasan global dan bencana alam membuat saya merasa gelisah dan cemas. | News about global warming and natural disasters makes me feel restless and anxious. |
| X2 | Affective | Saya merasa sedih dan tidak berdaya ketika melihat kerusakan ekosistem di sekitar saya. | I feel sad and helpless when I see ecosystem damage around me. |
| X3 | Affective | Kecemasan terhadap isu lingkungan kadang membuat saya merasa tertekan atau sulit rileks. | Anxiety about environmental issues sometimes makes me feel distressed or unable to relax. |
| X4 | Affective | Saya sering merasa cemas ketika membaca berita tentang punahnya spesies hewan atau tumbuhan akibat perubahan iklim. | I often feel anxious when reading news about the extinction of animal or plant species due to climate change. |
| X5 | Cognitive | Rasa cemas akan kerusakan lingkungan kadang mengganggu fokus saya dalam belajar/beraktivitas. | Anxiety about environmental degradation sometimes disrupts my focus in studying or daily activities. |
| X6 | Cognitive | Ketidakpastian kondisi iklim membuat saya ragu dan cemas ketika membayangkan masa depan saya. | Climate uncertainty makes me hesitant and anxious when imagining my future. |
| X7 | Cognitive | Saya merasa masa depan generasi saya terancam jika krisis lingkungan saat ini tidak ditangani. | I feel my generation's future is threatened if the current environmental crisis is not addressed. |
| X8 | Risk | Saya percaya bahwa perubahan iklim merupakan ancaman langsung bagi keselamatan dan kesehatan keluarga saya. | I believe climate change poses a direct threat to my family's safety and health. |
| X9 | Risk | Lingkungan tempat tinggal saya saat ini sangat rentan terhadap dampak negatif bencana iklim. | The area where I currently live is highly vulnerable to the negative impacts of climate disasters. |
| X10 | Risk | Krisis lingkungan saat ini sudah berada pada tingkat yang sangat darurat dan membahayakan. | The current environmental crisis has reached a critical emergency level and is dangerous. |

### Construct Z: Family Communication and Emotional Support (10 Items)

| Item | Facet | Indonesian Item (Administered) | English Translation |
| :--- | :--- | :--- | :--- |
| Z1 | Conversation | Orang tua saya terbuka untuk mendiskusikan topik sosial dan isu-isu lingkungan di rumah. | My parents are open to discussing social topics and environmental issues at home. |
| Z2 | Conversation | Saya merasa bebas menyampaikan pandangan atau kekhawatiran saya tanpa takut dihakimi keluarga. | I feel free to express my views or concerns without fear of being judged by my family. |
| Z3 | Conversation | Keluarga kami terbiasa membicarakan fenomena alam/lingkungan saat sedang berkumpul bersama. | Our family is accustomed to talking about natural or environmental phenomena when gathering together. |
| Z4 | Validation | Orang tua mendengarkan dan memvalidasi perasaan cemas saya mengenai krisis lingkungan (tidak meremehkan). | My parents listen to and validate my anxious feelings about the environmental crisis (without dismissing them). |
| Z5 | Validation | Anggota keluarga memberikan rasa aman dan dorongan positif ketika saya merasa stres. | Family members provide emotional safety and positive encouragement when I feel stressed. |
| Z6 | Validation | Keluarga saya mendukung gagasan-gagasan baru yang saya usulkan terkait pola hidup ramah lingkungan. | My family supports new ideas that I propose regarding environmentally friendly lifestyles. |
| Z7 | Validation | Orang tua saya tidak pernah menganggap sepele atau menertawakan gagasan lingkungan yang saya sampaikan. | My parents never trivialize or laugh at the environmental ideas I share. |
| Z8 | Modeling | Orang tua saya memberikan contoh nyata dalam menerapkan kebiasaan hemat energi dan minim sampah. | My parents set a concrete example in practicing energy-saving and low-waste habits. |
| Z9 | Modeling | Keluarga memfasilitasi perlengkapan yang mendukung gaya hidup ramah lingkungan di rumah (misal: tempat sampah terpilah). | My family provides household facilities that support an eco-friendly lifestyle (e.g., separated waste bins). |
| Z10 | Modeling | Kami secara bersama-sama melakukan tindakan nyata untuk menjaga kelestarian lingkungan rumah. | We collectively take concrete actions to maintain the environmental sustainability of our home. |

### Construct Y: Constructive Eco-Coping and Pro-Environmental Action (10 Items)

| Item | Facet | Indonesian Item (Administered) | English Translation |
| :--- | :--- | :--- | :--- |
| Y1 | Eco-Coping | Saya menyalurkan rasa cemas dengan aktif mencari informasi tepercaya mengenai solusi krisis lingkungan. | I channel my anxiety by actively seeking trustworthy information on environmental crisis solutions. |
| Y2 | Eco-Coping | Melakukan tindakan ramah lingkungan membantu saya merasa lebih tenang dan berdaya dalam menghadapi eco-anxiety. | Taking eco-friendly actions helps me feel calmer and more empowered when facing eco-anxiety. |
| Y3 | Eco-Coping | Saya berusaha memahami keterkaitan antara gaya hidup sehari-hari dengan dampaknya terhadap iklim global. | I try to understand the connection between daily lifestyles and their impact on the global climate. |
| Y4 | Domestic PEB | Saya secara konsisten menghemat penggunaan listrik dan air di rumah. | I consistently conserve electricity and water at home. |
| Y5 | Domestic PEB | Saya secara aktif memilah sampah dan mengurangi penggunaan plastik sekali pakai di rumah. | I actively sort waste and reduce single-use plastic consumption at home. |
| Y6 | Domestic PEB | Saya memilih dan membeli produk yang lebih ramah lingkungan atau minim kemasan berlebih. | I choose and purchase products that are more environmentally friendly or have minimal excess packaging. |
| Y7 | Domestic PEB | Saya berusaha memperpanjang usia pakai barang-barang di rumah (seperti pakaian/peralatan) daripada langsung membeli yang baru. | I try to extend the lifespan of household items (such as clothing or appliances) rather than immediately buying new ones. |
| Y8 | Civic Action | Saya meluangkan waktu untuk bergabung/berpartisipasi dalam kegiatan organisasi atau gerakan lingkungan. | I make time to join or participate in environmental organizations or movements. |
| Y9 | Civic Action | Saya mengajak teman atau lingkungan sekitar untuk mulai menerapkan kebiasaan ramah lingkungan. | I encourage friends or people around me to start adopting environmentally friendly habits. |
| Y10 | Civic Action | Saya aktif membagikan konten atau menyuarakan kesadaran lingkungan melalui media sosial/forum komunitas. | I actively share content or voice environmental awareness through social media or community forums. |
