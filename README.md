# 🚚 Supply Chain Analytics — Power BI

![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=flat&logo=powerbi&logoColor=black)
![DAX](https://img.shields.io/badge/DAX-Snapshot%20Measures-E66C37?style=flat)
![Power Query](https://img.shields.io/badge/Power%20Query-M-12239E?style=flat)
![Supply Chain](https://img.shields.io/badge/Domain-Procurement%20%26%20Inventory-5A2A00?style=flat)

A procurement and inventory report that scores **18 suppliers** on on-time delivery, fill rate, quality (PPM) and lead time. It also monitors **inventory health** (value, days of supply, stockouts and safety-stock breaches) across 4 distribution centres.

---

## 🧾 Project Summary

| | |
|---|---|
| **Project Name** | Supply Chain Analytics |
| **Tools / Technologies** | Power BI Desktop, Power BI Service, DAX, Power Query (M), Data Modelling, CSV / Excel, Git |
| **Role** | BI Architect · Semantic Modelling & Power BI Development |
| **Domain** | Supply Chain — Procurement & Inventory |
| **Data** | 4,299 purchase orders · 8,400 inventory snapshots · 18 suppliers · 60 items · 4 warehouses · Jan 2024 – Nov 2026 |

### Description
Operations leadership lacked visibility into supplier reliability and stock risk, and stockouts were found too late. This report has two pages. **Procurement & Supplier Performance** has OTD trend against a 90% target, spend mix, a supplier scorecard with conditional formatting, and lead time by sourcing country. **Inventory Health** has inventory value trend, stockout days by warehouse, ABC value split and a days-of-supply heatmap by category and warehouse.

---

## 📸 Report Snapshots

### Page 1 — Procurement & Supplier Performance
![Procurement & Supplier Performance](images/1-procurement.png)

### Page 2 — Inventory Health
![Inventory Health](images/2-inventory.png)

---

## 🛠️ Responsibilities

- Defined supplier KPIs with procurement: **On-Time Delivery %, Fill Rate %, Defect PPM, Average Lead Time and Spend**.
- Modelled **two fact tables at different grains**: purchase-order lines (transactional) and month-end inventory snapshots (periodic), sharing `DimItem`, `DimWarehouse` and `DimDate`.
- Built Power Query logic for **on-time flags, lead-time days, open/closed status** and ABC classification, so measures stay simple.
- Wrote **snapshot-aware DAX** that always reads the latest snapshot in context for inventory value, days of supply and safety-stock breaches.
- Designed a **supplier scorecard** with traffic-light conditional formatting and a drill-through to PO-level detail.
- Built a **days-of-supply heatmap** (category × warehouse) to show over- and under-stocked positions.
- Set up **data alerts in Power BI Service** for OTD falling below target and positions below safety stock.
- Validated KPIs against ERP purchase-order reports with the procurement team.

---

## 🗂️ Data Model

```mermaid
erDiagram
    DimDate ||--o{ FactPurchaseOrders : "OrderDate"
    DimDate ||--o{ FactInventorySnapshot : "SnapshotDate"
    DimSupplier ||--o{ FactPurchaseOrders : "SupplierKey"
    DimItem ||--o{ FactPurchaseOrders : "ItemKey"
    DimItem ||--o{ FactInventorySnapshot : "ItemKey"
    DimWarehouse ||--o{ FactPurchaseOrders : "WarehouseKey"
    DimWarehouse ||--o{ FactInventorySnapshot : "WarehouseKey"
```

- Inventory is a **periodic snapshot fact**, so stock levels use the latest snapshot and are never summed across months.
- `DimItem` holds unit cost, ABC class, safety stock and reorder point for threshold comparisons.

---

## 🧮 Key DAX Measures

```DAX
On-Time Delivery % =
DIVIDE ( CALCULATE ( [Closed POs], FactPurchaseOrders[IsOnTime] = TRUE () ), [Closed POs] )

Defect PPM = DIVIDE ( SUM ( FactPurchaseOrders[DefectiveQty] ),
                      SUM ( FactPurchaseOrders[ReceivedQty] ) ) * 1000000

Inventory Value =
VAR _last = CALCULATE ( MAX ( FactInventorySnapshot[SnapshotDate] ) )
RETURN CALCULATE ( SUMX ( FactInventorySnapshot,
            FactInventorySnapshot[OnHandUnits] * RELATED ( DimItem[UnitCostINR] ) ),
        DimDate[Date] = _last )
```

The full measure library is in [`dax/measures.dax`](dax/measures.dax). The M queries are in [`power-query/queries.pq`](power-query/queries.pq).

---

## 💡 Key Insights

| # | Insight | Business Action |
|---|---|---|
| 1 | On-time delivery improved to **85.2%** from 83.6% PY, but is still **below the 90% target**. | Make OTD a contractual SLA and review it quarterly with suppliers. |
| 2 | **Supplier A (China) delivers on time only 61.6% of the time**. Supplier C reaches **98.3%**. | Shift volume towards reliable suppliers and dual-source critical items. |
| 3 | **3 suppliers are "Under Review"** and dominate the bottom of the OTD scorecard. | Start supplier development plans or plan an exit. |
| 4 | **Germany and China have the longest lead times (~19–21 days)**; India averages ~6 days. | Raise safety stock for long-lead items or nearshore where cost-effective. |
| 5 | **16 of 240 item-warehouse positions are below safety stock**, and **Chennai DC** has the most stockout days. | Rebalance stock between DCs and review reorder points for Chennai. |

---

## 🧗 Challenges & How I Solved Them

| Challenge | Solution |
|---|---|
| **Inventory snapshots summed across months** gave inflated stock values. | Wrote snapshot-aware measures that filter to the **latest snapshot date** in the current context. |
| **Open POs distorted OTD and lead time**, because they have no receipt date yet. | Added a Status column in Power Query and measured OTD, fill rate and lead time on **closed POs only**. |
| **Two facts at different grains** (PO lines and monthly snapshots). | Shared conformed dimensions and kept the facts separate, with no direct fact-to-fact relationships. |
| **Supplier scorecard was hard to scan** with 9 metrics. | Sorted by worst OTD and added traffic-light formatting (≥ 90% green, 80–90% amber, < 80% red). |
| **Late stockout detection.** | Configured Power BI Service alerts on safety-stock breaches and OTD dips. |

---

## 🎯 Key Takeaways

- **Know your fact type:** transactional, periodic-snapshot and accumulating facts each need different DAX patterns.
- **Define KPIs on the right population:** OTD on closed orders only, so figures are not distorted by data timing.
- **Scorecards drive behaviour:** a ranked supplier view with clear thresholds makes supplier reviews more focused.
- **Thresholds belong in the model:** keeping safety stock and reorder points on `DimItem` makes exception reporting simple.
- **Alerts turn a dashboard into a monitoring tool.**

---

## 🧰 Tech Used

| Category | Tools |
|---|---|
| BI & Visualisation | Power BI Desktop, Power BI Service (data alerts, drill-through) |
| Data Preparation | Power Query (M), CSV / Excel |
| Modelling & Calculation | Multi-grain star schema, DAX (snapshot measures, conditional formatting) |
| Version Control | Git & GitHub |

---

## 📁 Repository Structure

```
supply-chain-analytics/
├── data/                  # Suppliers, items, warehouses, POs, inventory snapshots
├── dax/measures.dax       # Full DAX measure library
├── power-query/queries.pq # Power Query (M) scripts
├── images/                # Report page snapshots
└── README.md
```

## ▶️ How to Use
1. Clone the repository.
2. In Power BI Desktop, set the `DataFolder` parameter to the local `data/` path. The queries are in `power-query/queries.pq`.
3. Create `DimDate` and the measures from `dax/measures.dax`, then refresh.

> **Note:** The dataset is synthetic and was generated for portfolio purposes. It contains no real supplier data.

---
<sub>Part of the <a href="https://github.com/NeerajRawatDataAnalyst">Neeraj Rawat — Data & AI Architecture portfolio</a> (BI & Semantic Modelling track).</sub>
