# Cleaning rules and data log: Amsterdam short-term rentals

Project folder: C:\Users\kanak\airbnb-market-analysis
Source: Inside Airbnb, Amsterdam (listings.csv.gz, reviews.csv.gz, neighbourhoods.csv)
Snapshot date: 14 September 2026
Licence: CC BY 4.0. Credit: Inside Airbnb (https://insideairbnb.com/get-the-data/)
Currency: local currency as published by Inside Airbnb. No conversion applied.
Tools: Python (Jupyter), DuckDB, SQL, Power BI
SQL files: sql/01_stage.sql, sql/02_clean.sql, sql/03_analysis.sql, sql/04_followup.sql

## 1. Definitions
- Active listing: at least 1 review in the last 12 months (reviews_ltm >= 1). A listing can be
  booked without being reviewed, so this is a conservative proxy.
- Priced listing: has a price in the snapshot (has_price = 1).
- Estimated revenue / estimated occupancy: Inside Airbnb model columns
  (estimated_revenue_l365d, estimated_occupancy_l365d). They are estimates, not actual bookings.
- Short-term stay: minimum_nights of 29 or fewer.

## 2. Raw data checks
- listings.csv.gz: 10,612 rows, 10,612 unique listing ids (no duplicates).
- reviews.csv.gz: 571,927 rows (only listing_id, review id and date were loaded).
- Missing values in raw listings: price 4,573; estimated revenue 4,573 (same listings as price);
  rating 1,002; licence 466.
- Room types (raw): Entire home/apt 8,579; Private room 1,987; Hotel room 24; Shared room 22.

## 3. Cleaning rules (9)
| # | Rule | Rows affected | Why |
|---|------|---------------|-----|
| 1 | One row per listing: checked for duplicate ids | 0 removed (10,612 unique) | Duplicates would double-count |
| 2 | Price converted from text ("$1,234.00") to a number | all rows | Text cannot be averaged or sorted |
| 3 | Missing price is kept and flagged (has_price = 0) | 4,573 raw rows; 4,527 remain in clean data | Dropping them would remove supply from all counts. Medians skip blank prices. |
| 4 | Price outside 10 to 2,000 removed | 10 removed (all above 2,000, highest 11,681; none below 10) | Likely errors or extreme outliers. About 0.17% of priced rows. |
| 5 | Minimum nights above 29 removed | 82 removed | Long stays are a different market |
| 6 | Minimum nights missing removed | 268 removed | Cannot tell whether they are short-term stays |
| 7 | is_active flag added (>= 1 review in last 12 months) | 6,277 active; 3,975 not active | Separates real market activity from dormant listings |
| 8 | Derived groups: host_type (1 / 2-4 / 5+ listings, from calculated_host_listings_count), rating_band (4.8+, 4.5-4.79, below 4.5, no rating), capacity_band (1-2, 3-4, 5-6, 7+ guests), licence_status (number entered / Exempt / field empty) | all rows | Allows comparison. The host-type thresholds are a judgement call. |
| 9 | Missing ratings, bedrooms and other values are NOT filled in | none | Imputing would invent data |

## 4. Reconciliation (waterfall)
| Step | Stage | Rows |
|------|-------|------|
| 1 | Raw rows | 10,612 |
| 2 | Price missing (kept, information only) | 4,573 |
| 3 | Removed: price outside 10-2,000 | 10 |
| 4 | Removed: minimum nights above 29 | 82 |
| 5 | Removed: minimum nights missing | 268 |
| 6 | Final rows in listings_clean | 10,252 |
| 7 | of which with price | 5,725 |
| 8 | of which active | 6,277 |
Check: 10,612 - 10 - 82 - 268 = 10,252. Reconciles: True.

## 5. What the data checks showed
### 5.1 Missing prices
4,527 of 10,252 clean listings (44%) have no price.
| | No price | Has price |
|---|---|---|
| Listings | 4,527 | 5,725 |
| Active | 39.2% | 78.6% |
| Median days available per year | 0 | 153 |
| Median reviews in last 12 months | 0 | 4 |
| Median estimated occupancy (nights) | 0 | 31 |
| Entire homes | 93.3% | 74.6% |


Most unpriced listings look dormant. Still, 4,502 of 6,277 active listings have a price (71.7%),
so price and revenue figures cover about 72% of active listings. The reason for missing price is
not confirmed in the data dictionary. The pattern is consistent with listings that had no open
dates when the snapshot was taken.

### 5.2 Licence field (host-entered, not verified)
- Active listings: number entered 5,781 (92.1%); Exempt 436 (6.9%); field empty 60 (1.0%).
- One value (ABCD 1234 AB12 89EF A0F9) appears 10 times and looks like a placeholder.
- Results by licence group are inconsistent across room types, so no conclusion is drawn.
  Wording rule: say "licence number entered", never "licensed".

### 5.3 Room types (active)
Entire home/apt 4,933 (78.6%); Private room 1,308 (20.8%); Shared room 22; Hotel room 14.
Hotel and shared rooms are too small to interpret.
Price coverage differs: 66.4% of active entire homes have a price vs 91.1% of private rooms.

### 5.4 Host type and room type (confounding check)
The host-type pattern reverses between entire homes and private rooms, so host type is always
shown split by room type and is not treated as a driver on its own.

## 6. Analysis rules
- Medians, not means (a few very high values distort averages).
- All comparisons use active listings only.
- Price and revenue medians use only active listings with a price (4,502 of 6,277).
- Dashboard shows neighbourhoods with 50+ priced active listings (17 neighbourhoods).
  Osdorp (31 priced listings) is excluded as too small.
- Capacity and rating comparisons use entire homes only (4,933 active, 3,276 priced).
- Host type is shown for entire homes and private rooms only, split by room type.
- Seasonality uses review dates for 36 full months (September 2023 to August 2026) and only
  covers listings still present in this snapshot. It is a proxy for guest activity, not bookings.
- Licence field: counts only, no ranking.

## 7. Verification log
- [x] Raw rows = unique ids (10,612)
- [x] Waterfall reconciles (10,612 - 10 - 82 - 268 = 10,252)
- [x] Pandas recomputation matches SQL Q1: 6,277 active; 4,502 with price; median price 285;
      median estimated revenue 14,860
- [x] Neighbourhood counts add up to 6,277 active
- [x] Room type, host type, rating band and licence groups each add up to 6,277 active and 4,502 priced
- [x] Capacity bands add up to the 4,933 active entire homes
- [x] Power BI cards and charts match the SQL numbers (checked 28 November 2026)
- [x] Revenue formula: est_revenue = price x est_occupancy. Median ratio 1.0; exact match (within 1 unit)
      for all 4,502 priced listings with non-zero estimated occupancy
- [x] Occupancy by neighbourhood (priced active listings): Centrum-West 148 nights (price 282);
      Centrum-Oost 86 (280); Zuid 31 (332); De Pijp 36 (341); De Baarsjes - Oud-West 31 (322)
- [x] Host-type median for 5+ listings: SQL 20,231 vs pandas 20,230, a rounding difference of 1
      (even number of values, median ends in .5) [keep only if the optional cell printed 20230.5]

## 8. Known limitations
- Estimated revenue is Inside Airbnb's model, not actual income, and excludes costs and taxes.
- 28% of active listings have no price and are missing from every price and revenue figure.
- Price coverage differs by group (65% of single-listing entire homes vs about 83% for multi-listing
  hosts), which can bias comparisons.
- Single snapshot: no trends can be read from it.
- All patterns are associations, not causes.
- Data is public information scraped by Inside Airbnb, not Airbnb internal data.
- Estimated revenue = asking price on the snapshot date x Inside Airbnb's estimated occupancy nights.
  It reflects asking prices and a review-based occupancy model, not realised prices or bookings.
- Medians of price and occupancy cannot be multiplied to get median revenue.
