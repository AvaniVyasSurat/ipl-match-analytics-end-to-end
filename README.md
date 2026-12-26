# IPL Match Analytics (2008–2019) — End-to-End Data Analytics Project

**Author:** Avani Vyas  
**Tools & Tech Stack:** Python (`pandas`, `numpy`, `matplotlib`, `seaborn`) • MySQL 8+ • Microsoft Power BI (Power Query & DAX)

---
## Dashboard Preview
![Executive Overview](page1_Executive_Overview.png)
![Venue & Team Strategy](page2_Venue_%26_Team_Strategy.png)

## 1. Project Overview & Business Problem
In T20 cricket, the toss-winning captain must immediately decide whether to **bat** or **field** first with limited information about pitch and dew conditions. This end-to-end project analyzes **756 IPL matches across 12 seasons (2008–2019)** to answer:
1. Does winning the toss improve the chance of winning the match?
2. After winning the toss, is it better to **bat** or **field**?
3. Do **chasing** teams win more often than **defending** teams, and by what margins?
4. Do these patterns change by **venue** or **season**?

---

## 2. End-to-End Architecture
```
Raw Data (ipl_matches.csv)
   │
   ▼  Python (EDA & Data Cleaning)
   ├─ Standardized renamed teams (e.g., Delhi Daredevils → Delhi Capitals)
   ├─ Consolidated duplicate cities & 33 stadiums
   ├─ Engineered SQL/BI features: toss_winner_won, won_by, match_closeness
   └─ Exported clean_data.csv (756 rows × 21 columns)
   │
   ▼  MySQL (Business KPI Validation)
   └─ Verified overall win %, toss decision impact, venue chase %, and team leaderboards
   │
   ▼  Power BI (2-Page Interactive Dashboard)
   ├─ Page 1: Executive Overview (KPI cards, season trend, toss split, closeness, Top 10 MOM)
   └─ Page 2: Venue & Team Strategy (venue chase % with 50% benchmark, field vs bat by team, wins leaderboard)
```

---

## 3. Key Findings (Verified in Python, MySQL & Power BI)
- **Winning the toss alone is not enough:** Toss winners won **52.3%** of completed matches (393 of 752).
- **What you choose matters (~10% edge):** Teams choosing to **field first** won **56.3%** of matches, compared to **45.9%** when choosing to **bat first**.
- **Chasing dominates:** Chasing teams won **54.6%** of decisive normal matches (406 vs 337 defending).
- **Historical shift (2016+):** Captains choosing to field rose from ~55–68% (2008–2015) to **~82% from 2016–2019**.
- **Venue matters:** Among venues with 20+ decisive matches, **Sawai Mansingh Stadium** leads chasing at **68.1%**, whereas **M. A. Chidambaram Stadium (Chepauk)** is the only major venue favoring defending teams (<50% chase win rate).
- **Margins & Closeness:** Defending wins have a median margin of **22 runs** (right-skewed, max 146); chasing wins have a median of **6 wickets**. Only **14.1%** of non-DLS decisive matches are close finishes (≤10 runs or ≤3 wickets).

---

## 4. Strategic Recommendations
1. **Default Toss Call:** Field first (supported by 56.3% toss-decision win rate and 54.6% overall chase win rate).
2. **Venue Adjustments:**
   - **Strong case to field:** Sawai Mansingh Stadium (68.1% chase win rate).
   - **Consider batting first:** M. A. Chidambaram Stadium (Chepauk).
   - **Neutral grounds:** Wankhede, Feroz Shah Kotla, Maharashtra Cricket Association Stadium.
3. **Team-Specific Caution:** Punjab Kings has a notably weak record when batting first after winning the toss (~23.1%), whereas CSK and MI perform strongly under both choices.

---

## 5. Repository Files
| File | Description |
|---|---|
| `AvaniVyas_IPL_Updated.ipynb` | Python EDA, data cleaning, visualizations, and `clean_data.csv` export |
| `ipl_analysis.sql` | MySQL schema and 9 business KPI queries |
| `POWERBI_DASHBOARD_GUIDE.md` | Power Query steps, DAX measures, and 2-page dashboard blueprint |
| `IPL_End_to_End_Presentation.pptx` | Executive presentation summarizing problem, methodology, insights, and recommendations |

---

## 6. How to Run
1. Run `AvaniVyas_IPL_Updated.ipynb` with `ipl_matches.csv` to generate `clean_data.csv`.
2. Import `clean_data.csv` into MySQL (`ipl_db`) and run queries from `ipl_analysis.sql`.
3. Open your `.pbix` file in Power BI Desktop and refresh the data source pointing to `clean_data.csv`.
