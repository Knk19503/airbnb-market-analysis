# Amsterdam short-term rentals: estimated revenue analysis

**Question (practice scenario):** where do Amsterdam short-term rentals show the highest estimated revenue, and which listing characteristics go with it?

## Data
Inside Airbnb, Amsterdam, snapshot [14 September 2026]. Licence: CC BY 4.0. Source: https://insideairbnb.com/get-the-data/
Currency: "local currency".
Raw data is not included (see Inside Airbnb for download).

## Method
- Python (Jupyter) + DuckDB + SQL for loading, cleaning and analysis; Power BI for the dashboard.
- 10,612 listings loaded, 10,252 kept after 9 documented cleaning rules (see cleaning_rules.md).
- Active listing = at least 1 review in the last 12 months (6,277). Price and revenue figures use the 4,502 active listings with a price.

## Key findings (medians; association, not causation)
- Centrum-West: 37,740 and Centrum-Oost: 25,345 median estimated annual revenue vs 14,860 citywide.
- Estimated revenue rises with capacity for entire homes (9,245 for 1-2 guests to 42,387 for 7+; 7+ has only 51 priced listings).
- Host-type results reverse between entire homes and private rooms, so host type is not a reliable driver by itself.
- Review activity peaks in April-May and September-October and is lowest in December-February.

## Limitations
- Estimated revenue = asking price on the snapshot date x Inside Airbnb's estimated occupancy nights (checked, exact match). It is a model estimate, not actual income, and excludes costs and taxes.
- Centrum's lead comes from higher estimated occupancy (median 148 and 86 nights), not higher prices.
- 28% of active listings have no price and are excluded from price and revenue figures.
- Single snapshot; no trends. Reviews undercount earlier months.

## Repo contents
notebooks/ (01 to 05), sql/, dashboard/ (airbnb_amsterdam.pbix, screenshots, exported CSVs), reports/ (memo), cleaning_rules.md
