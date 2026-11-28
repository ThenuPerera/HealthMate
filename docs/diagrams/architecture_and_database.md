# HealthMate – Architecture and Database Diagrams

## 1. MVVM Architecture Diagram

HealthMate follows a simple **Model–View–ViewModel (MVVM)** architecture with **Provider** (`ChangeNotifier`) for state management and **sqflite** for local SQLite persistence.

```mermaid
flowchart TD
    subgraph Views["Views (Flutter UI)"]
        D["DashboardScreen\n(Today's Totals & Quick Actions)"]
        A["AddRecordScreen\n(Add / Edit Form + Validation)"]
        H["HistoryScreen\n(List, Date Filter, Edit, Delete)"]
    end

    subgraph ViewModel["ViewModel (Provider / ChangeNotifier)"]
        VM["HealthViewModel\n- records\n- selectedDateFilter\n- todaySteps / todayCalories / todayWater\n- isLoading / errorMessage"]
    end

    subgraph Repository["Repository"]
        R["HealthRepository\n- fetchAllRecords()\n- fetchRecordsByDate()\n- addRecord() / updateRecord() / deleteRecord()\n- getDailyTotals()"]
    end

    subgraph Database["Local Persistence (SQLite)"]
        DB["DatabaseHelper\n(healthmate.db)"]
        TBL["Table: health_records\n(id, date, steps, calories, water)"]
    end

    D -->|"Watches state via Consumer"| VM
    A -->|"Calls addRecord / updateRecord"| VM
    H -->|"Calls filterByDate / deleteRecord"| VM
    VM -->|"Delegates data operations"| R
    R -->|"Calls parameterised SQL queries"| DB
    DB --> TBL
```

## 2. Database Table Diagram

Database file: `healthmate.db` (version 1)

```mermaid
erDiagram
    health_records {
        INTEGER id PK "AUTOINCREMENT"
        TEXT date "NOT NULL, YYYY-MM-DD"
        INTEGER steps "NOT NULL, >= 0"
        INTEGER calories "NOT NULL, >= 0 (kcal)"
        INTEGER water "NOT NULL, >= 0 (ml)"
    }
```

### Column Summary

| Column | SQLite Type | Constraints | Description |
| --- | --- | --- | --- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Unique identifier for each record |
| `date` | `TEXT` | `NOT NULL` | Record date in `YYYY-MM-DD` format |
| `steps` | `INTEGER` | `NOT NULL` | Number of steps walked |
| `calories` | `INTEGER` | `NOT NULL` | Calories burned in kcal |
| `water` | `INTEGER` | `NOT NULL` | Water intake in millilitres (ml) |

