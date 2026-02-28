# 🏠 Local Lakehouse

A fully working data lakehouse running on your laptop using Docker.
Built with **dbt · Airflow · Trino · Apache Iceberg · Nessie · MinIO**.

---

## Architecture

```
Airflow (orchestration)
  └─▶ dbt (SQL transformations)
        └─▶ Trino (distributed SQL engine)
              └─▶ Apache Iceberg (open table format)
                    ├─▶ Nessie (Git-like catalog)
                    └─▶ MinIO (local S3-compatible storage)
```

### Medallion Layers

```
seeds/ (CSV)  →  iceberg.landing  →  iceberg.staging  →  iceberg.curated
                  (raw data)          (cleaned data)       (business logic)
```

---

## Stack

| Tool | Role | Local URL |
|---|---|---|
| **MinIO** | Object storage (local S3) | http://localhost:9001 |
| **Nessie** | Iceberg table catalog | http://localhost:19120 |
| **Trino** | Distributed SQL engine | http://localhost:8080 |
| **Airflow** | Pipeline orchestration | http://localhost:8081 |

### Credentials

| Service | Username | Password |
|---|---|---|
| MinIO | admin | password |
| Airflow | airflow | airflow |
| Trino | (none) | (none) |

---

## Prerequisites

- Docker Desktop with **at least 8 GB RAM** allocated
- Git

---

## Project Structure

```
lakehouse/
├── docker-compose-lake.yaml       # MinIO + Nessie
├── docker-compose-trino.yaml      # Trino coordinator + worker
├── docker-compose-airflow.yaml    # Airflow + Postgres
├── Dockerfile.airflow             # Custom Airflow image with dbt-trino
├── requirements-dbt.txt           # dbt-core + dbt-trino
├── manage.sh                      # Start/stop all layers
├── trino_config/
│   ├── coordinator/
│   │   ├── config.properties
│   │   ├── jvm.config
│   │   └── node.properties
│   ├── worker/
│   │   ├── config.properties
│   │   ├── jvm.config
│   │   └── node.properties
│   └── catalog/
│       └── iceberg.properties     # Trino → Nessie → MinIO wiring
└── dags/
    ├── dbt_dag.py                 # Airflow DAG
    ├── custom_operator/
    │   ├── __init__.py
    │   └── dbt_operator.py        # Custom dbtRunner Airflow operator
    └── dbt_trino/
        ├── dbt_project.yml
        ├── profiles.yml
        ├── macros/
        │   └── generate_schema_name.sql
        ├── seeds/                 # Raw CSV input data
        │   ├── product.csv
        │   ├── product_category.csv
        │   ├── product_subcategory.csv
        │   ├── territories.csv
        │   └── sale.csv
        └── models/
            ├── staging/
            │   ├── stg_product.sql
            │   ├── stg_product_category.sql
            │   ├── stg_product_subcategory.sql
            │   ├── stg_territories.sql
            │   └── stg_sale.sql
            └── curated/
                ├── dim_product.sql
                ├── dim_territory.sql
                └── fact_sale.sql
```

---

## Quick Start

### 1. Start All Layers

```bash
./manage.sh start
```

This starts all three layers in order:
1. **Lake layer** — MinIO + Nessie (waits 25s)
2. **Trino layer** — coordinator + worker + schema init (waits 30s)
3. **Airflow layer** — builds custom image + starts all services

First run takes **5–8 minutes** (Docker pulls images + builds Airflow image with dbt).

### 2. Verify All Containers

```bash
docker ps --format "table {{.Names}}\t{{.Status}}"
```

Expected:
```
minio                Up
nessie               Up
trino-coordinator    Up
trino-worker         Up
airflow-postgres     Up
airflow-webserver    Up
airflow-scheduler    Up
```

### 3. Run the Pipeline

1. Open **http://localhost:8081** → login `airflow / airflow`
2. Find `dbt_pipeline` → click the toggle to **unpause**
3. Click **▶ Trigger DAG**
4. Watch `dbt_seed` → `dbt_run` both turn green ✅

### 4. Stop Everything

```bash
./manage.sh stop
```

Data in MinIO persists across restarts.

---

## Run dbt Manually

All dbt commands must run inside the Airflow container:

```bash
# Check connection to Trino
docker exec -it --user airflow airflow-scheduler \
  dbt debug --profiles-dir /opt/airflow/dags/dbt_trino \
            --project-dir /opt/airflow/dags/dbt_trino

# Load CSV seeds into iceberg.landing
docker exec -it --user airflow airflow-scheduler \
  dbt seed --profiles-dir /opt/airflow/dags/dbt_trino \
           --project-dir /opt/airflow/dags/dbt_trino

# Run all models (staging + curated)
docker exec -it --user airflow airflow-scheduler \
  dbt run --profiles-dir /opt/airflow/dags/dbt_trino \
          --project-dir /opt/airflow/dags/dbt_trino

# Run dbt tests
docker exec -it --user airflow airflow-scheduler \
  dbt test --profiles-dir /opt/airflow/dags/dbt_trino \
           --project-dir /opt/airflow/dags/dbt_trino
```

---

## Query the Lakehouse via Trino

```bash
docker exec -it trino-coordinator trino
```

```sql
-- List all schemas
SHOW SCHEMAS FROM iceberg;

-- List curated tables
SHOW TABLES FROM iceberg.curated;

-- Query fact table
SELECT * FROM iceberg.curated.fact_sale LIMIT 10;

-- Revenue by category
SELECT
    category_name,
    COUNT(*)           AS total_orders,
    SUM(total_revenue) AS total_revenue
FROM iceberg.curated.fact_sale
GROUP BY category_name
ORDER BY total_revenue DESC;

-- Revenue by region
SELECT
    region,
    SUM(total_revenue) AS revenue
FROM iceberg.curated.fact_sale
GROUP BY region
ORDER BY revenue DESC;

-- Iceberg time travel (query a previous snapshot)
SELECT * FROM iceberg.curated.fact_sale
FOR VERSION AS OF 1;

-- View Iceberg snapshots
SELECT * FROM iceberg.curated."fact_sale$snapshots";
```

---

## Key Config Files Explained

### `trino_config/catalog/iceberg.properties`
Wires Trino to Nessie (catalog) and MinIO (storage).
The filename `iceberg` becomes the catalog name used in all SQL: `iceberg.schema.table`.

### `dags/dbt_trino/profiles.yml`
Connects dbt to Trino. The `user` field is required by dbt-trino even without authentication.

### `dags/dbt_trino/macros/generate_schema_name.sql`
Overrides dbt's default schema naming. Without this, dbt creates
`staging_curated` instead of `curated`. This macro makes schema
names use the custom name as-is.

### `dags/custom_operator/dbt_operator.py`
Custom Airflow operator using `dbtRunner` (dbt's Python API).
Airflow has no built-in dbt Core operator, only dbt Cloud.

---

## Data Model

```
iceberg.landing          iceberg.staging              iceberg.curated
─────────────────        ─────────────────────        ─────────────────────
product                  stg_product                  dim_product
product_category    →    stg_product_category    →    dim_territory
product_subcategory      stg_product_subcategory      fact_sale
territories              stg_territories
sale                     stg_sale
```

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `s3.path-style-access` invalid | Remove inline `#` comments from `.properties` files |
| Nessie 404 on schema create | Use `/api/v1` not `/api/v2` in `iceberg.properties` (Trino 435 uses v1 client) |
| `'user' is a required property` | Add `user: admin` to `profiles.yml` |
| `dbt found more than one package named dbt_trino` | Rename `name:` in `dbt_project.yml` to anything other than `dbt_trino` |
| Tables created as `staging_curated` instead of `curated` | Add `macros/generate_schema_name.sql` override |
| `zsh: command not found: dbt` | Run dbt inside the container with `docker exec -it --user airflow airflow-scheduler dbt ...` |

---

## Things to Try Next

- **Time travel** — query older Iceberg snapshots with `FOR VERSION AS OF`
- **Schema evolution** — add a column to a model and rerun without rewriting data
- **Nessie branches** — create a `dev` branch, test changes, merge like a Git PR
- **dbt tests** — add `not_null` and `unique` tests in a `schema.yml` file
- **Add your own data** — drop any CSV into `seeds/` and write new models

---

## Version Reference

| Tool | Version |
|---|---|
| Trino | 435 |
| Apache Airflow | 2.9.2 |
| dbt-core | 1.9.3 |
| dbt-trino | 1.9.3 |
| MinIO | latest |
| Nessie | latest |
| Python | 3.11 |
