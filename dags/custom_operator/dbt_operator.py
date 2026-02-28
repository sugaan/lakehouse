from airflow.models import BaseOperator
from dbt.cli.main import dbtRunner


class DbtCoreOperator(BaseOperator):

    def __init__(self, dbt_command: list, project_dir: str, **kwargs):
        super().__init__(**kwargs)
        self.dbt_command = dbt_command
        self.project_dir = project_dir

    def execute(self, context):
        self.log.info(f"Running: dbt {' '.join(self.dbt_command)}")
        runner = dbtRunner()
        result = runner.invoke(
            self.dbt_command,
            project_dir=self.project_dir
        )
        if not result.success:
            raise Exception(f"dbt failed: {result.exception}")
        self.log.info("dbt command completed successfully")
