from airflow import DAG
from airflow.utils.dates import days_ago
from custom_operator.dbt_operator import DbtCoreOperator

DBT_DIR = "/opt/airflow/dags/dbt_trino"

with DAG(
    dag_id="dbt_pipeline",
    description="Lakehouse: seed -> staging -> curated via Trino + Iceberg",
    start_date=days_ago(1),
    schedule=None,
    catchup=False,
    tags=["dbt", "trino", "iceberg"],
) as dag:

    seed = DbtCoreOperator(
        task_id="dbt_seed",
        dbt_command=["seed", "--profiles-dir", DBT_DIR],
        project_dir=DBT_DIR,
    )

    run = DbtCoreOperator(
        task_id="dbt_run",
        dbt_command=["run", "--profiles-dir", DBT_DIR],
        project_dir=DBT_DIR,
    )

    seed >> run
