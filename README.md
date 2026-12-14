# Movie Rental Data Warehouse

[Report](report.pdf) · [Data model](model.png) · [Notebook with results](etl.ipynb) · [Charts](output/charts/)

The notebook imports [fileDB.sql](fileDB.sql) into MySQL, reads 13 of the 16 source tables with Pandas and loads a separate warehouse. It contains three fact tables, seven dimensions and a film-category bridge.

## Review the results

Open the report or notebook without running any code. The warehouse contains 16,044 rentals, 16,044 payments and 4,581 copies. All seven data quality checks passed.

## Run locally

1. Start MySQL Server on `localhost:3306` (tested on 8.4.13). Download and extract the whole project. Keep the original SQL dump unchanged.
2. From the project folder, run

   ```sh
   python -m pip install "pandas>=2.2,<3" "matplotlib>=3.7,<4" "SQLAlchemy>=2.0,<3" "PyMySQL[rsa]>=1.1,<2" "ipykernel>=6,<8" "jupyterlab>=4,<5"
   python -m jupyterlab
   ```

3. Open [etl.ipynb](etl.ipynb), select **Run All Cells** and enter your MySQL credentials. **Type YES only if both databases are dedicated to this project.** The import replaces source tables in `sakila_oltp` and the load refreshes `movie_rental_dw`.

[import_source.py](import_source.py) checks and restores the dump. The notebook applies [schema.sql](schema.sql) and saves the tables and charts in [output](output/). [verify.sql](verify.sql) contains optional read-only checks.
