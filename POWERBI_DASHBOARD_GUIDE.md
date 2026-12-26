# Power BI Dashboard Blueprint — IPL Match Analysis (2008–2019)

## 1. Data Source & Power Query Setup
1. Run `AvaniVyas_IPL_Updated.ipynb` to generate **`clean_data.csv`** (756 rows, 21 columns).
2. In Power BI Desktop: **Get Data -> Text/CSV -> `clean_data.csv`** (or connect directly to your SQL database table `ipl_matches`).
3. Verify data types in **Power Query**:
   - `id`, `season`, `dl_applied`, `win_by_runs`, `win_by_wickets`, `month`, `toss_winner_won` -> **Whole Number**
   - `date` -> **Date**
   - `team1`, `team2`, `toss_winner`, `toss_decision`, `result`, `winner`, `player_of_match`, `venue`, `city`, `won_by`, `match_closeness` -> **Text**

---

## 2. Core DAX Measures
Create a dedicated **`_Measures`** table and add these DAX measures:

```dax
Total Matches = COUNTROWS(clean_data)

Completed Matches =
CALCULATE(COUNTROWS(clean_data), NOT(ISBLANK(clean_data[winner])))

Decisive Matches =
CALCULATE(COUNTROWS(clean_data), clean_data[result] = "normal")

Toss Winner Win % =
DIVIDE(
    CALCULATE(SUM(clean_data[toss_winner_won]), NOT(ISBLANK(clean_data[winner]))),
    [Completed Matches],
    0
)

Field First Win % =
CALCULATE([Toss Winner Win %], clean_data[toss_decision] = "field")

Bat First Win % =
CALCULATE([Toss Winner Win %], clean_data[toss_decision] = "bat")

Chase Wins =
CALCULATE(COUNTROWS(clean_data), clean_data[result] = "normal", clean_data[won_by] = "chasing")

Defend Wins =
CALCULATE(COUNTROWS(clean_data), clean_data[result] = "normal", clean_data[won_by] = "defending")

Chase Win % =
DIVIDE([Chase Wins], [Decisive Matches], 0)

Close Match % =
DIVIDE(
    CALCULATE(COUNTROWS(clean_data), clean_data[match_closeness] = "Close"),
    CALCULATE(COUNTROWS(clean_data), clean_data[result] = "normal", clean_data[dl_applied] = 0),
    0
)

Avg Win Margin (Runs) =
CALCULATE(AVERAGE(clean_data[win_by_runs]), clean_data[win_by_runs] > 0, clean_data[dl_applied] = 0)
```
*(Format all `%` measures as Percentage with 1 decimal place.)*

---

## 3. Recommended 3-Page Dashboard Layout

### Page 1: Executive Overview
- **KPI Cards (Top Row):** `Total Matches` (756), `Toss Winner Win %` (52.3%), `Chase Win %` (54.6%), `Close Match %` (14.1%), `Field First Win %` (56.3%) vs `Bat First Win %` (45.9%).
- **Slicers:** `season`, `city`, `winner` (Team).
- **Charts:**
  1. **Line Chart:** `Chase Win %` & `% Choosing Field` by `season` (shows the 2016+ shift to fielding).
  2. **Donut Chart:** `Toss Decision` split (`field` 61.2% vs `bat` 38.8%).
  3. **Bar Chart:** `Matches` by `match_closeness` (`Close`, `Moderate`, `One-sided`).

### Page 2: Toss & Venue Strategy
- **Slicers:** `season`, `venue` (filter to venues with 20+ matches).
- **Charts:**
  1. **Horizontal Bar Chart:** `Chase Win %` by `venue` (with a 50% constant reference line — highlights Sawai Mansingh at 68.1% vs Chepauk < 50%).
  2. **Clustered Column Chart:** `Toss Winner Win %` by `toss_winner` comparing `field` vs `bat`.
  3. **Matrix Table:** `venue` | `Decisive Matches` | `Chase Win %` | `Recommended Toss Call` (Conditional formatting: Green >= 55%, Red < 48%).

### Page 3: Team & Player Performance
- **Charts:**
  1. **Horizontal Bar Chart:** `Total Wins` by `winner` (Franchise Leaderboard).
  2. **Horizontal Bar Chart:** Top 10 `player_of_match` by Match Count.
  3. **Detail Table:** Match-level drill-through (`date`, `team1`, `team2`, `venue`, `toss_winner`, `toss_decision`, `winner`, `win_by_runs`, `win_by_wickets`).
