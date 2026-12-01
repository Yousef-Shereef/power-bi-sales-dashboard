# Power BI Sales Dashboard

An interactive Power BI dashboard built from a messy sales export, made as a workshop project in the **Data Analysis Diploma at AMIT Learning** (2026).

The raw data had title rows above the headers, blank and duplicate rows, missing sales reps, country names spelled seven different ways, and system columns nobody needed. I cleaned it in Power Query, modelled it around a date table, wrote DAX measures, and built a one-page dashboard that answers five business questions.

**Tools:** Power BI Desktop · Power Query (M) · DAX · data modelling

## Data

| Source | Contents |
|---|---|
| `data/sales_practice.xlsx` | `Sales_Data_Raw` (raw sales export), `Monthly_Sales_Plan`, `Country_Dimension_Example`, `Dim_Date` |
| `data/products.pdf` | Product table (6 products in 3 categories), imported into Power BI straight from the PDF |

## 1. Cleaning in Power Query

Full code: [`power-query/sales_data_cleaning.m`](power-query/sales_data_cleaning.m)

| Problem in the raw export | Fix |
|---|---|
| Title rows above the header | Skipped them and promoted the real header row |
| 31 blank rows | Removed |
| 25 duplicate rows | Removed, leaving **1,500 orders** |
| 76 orders with no sales rep | Fill Down on `SalesRep` (after removing duplicates, so filling doesn't hide them) |
| Country written 7 ways (`EGYPT`, `egypt`, `SAUdi Arabia`…) | One *Capitalize Each Word* step instead of five case-sensitive replacements |
| City and zone in one column (`Cairo - East`) | Split on ` - ` into `City` and `Zone` |
| `System_Log_ID`, `Internal_Notes` | Removed |
| Wrong or missing data types | Set types for every column |
| — | Added `Order Type`: 10+ units = *Bulk Order*, otherwise *Standard Order* |

The plan table also needed fixing: its headers had trailing spaces, and its dates were US-format text, which I converted using the English (US) locale so they don't come out as the wrong months on a PC with other regional settings.

For the actual vs plan comparison I duplicated the sales query, added `Sales_Actual = UnitPrice × Quantity`, and grouped it by start of month (12 rows).

## 2. Data model

`Dim_Date` is marked as the date table and sits in the middle of the model. All relationships are many-to-one:

- `Sales_Data[OrderDate]` → `Dim_Date[Date]`
- `Sales_Monthly[Start of Month]` → `Dim_Date[Date]`
- `Monthly_Sales_Plan[Date]` → `Dim_Date[Date]`
- `Sales_Data[Country]` → `Country_Dimension_Example[CountryKey]`
- `Sales_Data[Product]` → `Products[Product]`

Because the actual and plan tables both link to `Dim_Date`, a single date slicer filters every visual, including the actual vs plan chart.

## 3. DAX measures

Full code: [`dax/measures.dax`](dax/measures.dax)

| Measure | Value |
|---|---|
| Total Sales (`SUMX` of price × quantity) | **66.18M** |
| Total Quantity | **15,903** units |
| Total Order Count (`DISTINCTCOUNT`) | **1,500** |
| Avg Sales per order (`AVERAGEX`) | **44,120** |
| Sales Rep Count | **5** |

## 4. Findings

| Question | Chart | Answer |
|---|---|---|
| Which product sells most? | Bar | **Laptop**, 32.95M: half of all sales. Desk is second at 12.33M |
| What share does each channel have? | Donut | Balanced: Distributor 34.7%, Retail 34.5%, Online 30.8% |
| How many opportunities reach Won? | Funnel | Lead 697 → Qualified 390 → Proposal 223 → Negotiation 118 → **Won 72** (about 10% of leads) |
| Which country sells most? | Column | **Egypt** 38.48M vs Saudi Arabia 27.70M |
| How do actual sales compare with plan? | Line | Actual beat plan in **9 of 12 months** and reached **126%** of plan for the year. It missed in March, May and (narrowly) December |

Sales are steady at about 4–7M a month while the plan swings from 1M to 13M, which suggests the plan itself needs revisiting, not just the sales.

Slicers for **Category**, **Order Type** and **Date** (between) let you filter the whole page. Category and Order Type don't change the plan line, because the plan only has dates and amounts.

## Files

```
sales_dashboard.pbix          Power BI report (open in Power BI Desktop)
data/                         source Excel workbook and product PDF
power-query/                  M code for the cleaning steps
dax/                          DAX measures
theme/                        custom dark theme and dashboard background
```

To open it: install [Power BI Desktop](https://www.microsoft.com/power-bi/desktop), open `sales_dashboard.pbix`, and if refresh asks for the data, point it at the files in `data/`.

## Author

**Yousef Shereef Wagih** · [LinkedIn](https://linkedin.com/in/yousef-shereef-b10058261) · [Kaggle](https://www.kaggle.com/yousefshereef)
