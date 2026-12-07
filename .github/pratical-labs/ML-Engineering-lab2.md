# MLOps Lifecycle - Lab 2: Salary Prediction

## 1. Lab objective

In this practical, you will build a salary classification prototype and turn
its notebook logic into a reproducible MLOps workflow.

The system uses four assets:

| Asset | DEV | STAGING | PROD |
| --- | --- | --- | --- |
| Data | Explore and prepare | Validate and test | Serve versioned data |
| Code | Prototype | Test automatically | Deploy validated code |
| Model | Train and compare | Evaluate and register | Serve and monitor |
| Environment | Local | PREPROD | PROD |

## 2. Learning questions

Before coding, answer:

1. What is the task?
2. What business decision depends on the prediction?
3. Which metric measures success?
4. Which data is required?
5. How will training and inference remain reproducible?
6. How will an experiment become a deployable model?

## 3. Prerequisites

Install and verify Git, GitHub CLI, `uv`, Python 3.11+, Docker, Make, and
Visual Studio Code.

```bash
git --version
gh --version
uv --version
python3 --version
docker --version
make --version
code --version
```

## 4. Clone the project

```bash
git clone <YOUR_REPOSITORY_URL>
cd MLOps-Nanodegree
uv sync
source .venv/bin/activate
code .
```

Create the main directories:

```bash
mkdir -p confs data/raw data/processed notebooks
mkdir -p src/salaries_prediction/{commons,io,job}
mkdir -p tests/{unit_tests,integration_tests,e2e_tests}
```

Keep the virtual environment, generated notebooks, data files, and MLflow
artifacts out of source modules.

## 5. Data science use case

### Census Adult Income dataset

Use the [UCI Census Income dataset](https://archive.ics.uci.edu/dataset/20/census+income),
also called the Adult dataset.

The task is binary classification:

- `<=50K`: annual income is not above USD 50,000
- `>50K`: annual income is above USD 50,000

### Business and ML framing

| Item | Requirement |
| --- | --- |
| Task | Binary classification |
| Target | `salary` |
| Main metric | F1-score |
| Additional metrics | Accuracy, precision, recall |
| False positive | Predict `>50K` when the true value is `<=50K` |
| False negative | Predict `<=50K` when the true value is `>50K` |
| Reproducibility | Fixed seed and recorded dependencies |

# Part I - Data science experimentation

## 6. Install development dependencies

Add the core dependencies:

```bash
uv add pandas pyarrow deltalake tabulate omegaconf
uv add scikit-learn pandera mlflow
uv add sweetviz --group notebooks
uv add pytest --group test
uv sync
```

Keep visualization libraries in the notebook dependency group. Do not add
notebook-only tools to the production runtime unless they are required.

## 7. Create the experimentation notebook

Create `notebooks/experiments.ipynb`.

The notebook must demonstrate the full sequence:

1. Ingest the raw dataset.
2. Inspect dimensions, types, and class distribution.
3. Clean missing and duplicate values.
4. Normalize text and labels.
5. Validate data quality.
6. Split train and test sets.
7. Train at least two models.
8. Compare metrics.
9. Log the winning experiment.

## 8. Ingest the raw data

Create the raw-data directory and download or copy the source dataset.


## 9. Explore the data

Run and explain the following analysis:

Write short conclusions for:

- numeric distributions;
- categorical cardinality;
- salary class balance;
- missing values;
- duplicate rows;
- uncommon values;
- possible outliers.

## 10. Clean and normalize

Build a cleaned DataFrame in memory:

Document these assumptions:

- `?` represents an unknown value.
- Missing rows are removed from the baseline experiment.
- Text values are trimmed and converted to lowercase.
- The target labels are normalized to `<=50k` and `>50k`.
- Duplicate records are removed before the split.

## 11. Validate data quality

Use Pandera to make data quality rules explicit and executable.


Add checks for every required column that is used by the model. A validation
failure must stop the pipeline. Never silently save invalid data.

## 12. Split the dataset

The split must satisfy these conditions:

- fixed random seed;
- stratification when class imbalance exists;
- no test-set preprocessing before the split;
- no test-set use during model selection;
- reproducible train and test sizes.

## 13. Build preprocessing and models

Train at least two models:

1. logistic regression;
2. random forest or gradient boosting.

Fit preprocessors only on training data. Save the complete pipeline, including
preprocessing and model, for later inference.

## 14. Evaluate models

For each model, report:

- accuracy;
- precision;
- recall;
- F1-score;
- confusion matrix.

Use the positive label `>50k`.

Choose the winning model using validation or cross-validation F1-score. Use
the test set once for final confirmation. Repeated test-set optimization
produces an overly optimistic result.

## 15. Track experiments with MLflow

Start the local tracking server:

```bash
mlflow ui --backend-store-uri sqlite:///mlflow.db
```

Open `http://127.0.0.1:5000`.

Each MLflow run must record:

- dataset name and version;
- code commit;
- random seed;
- train/test sizes;
- preprocessing choices;
- model name and parameters;
- accuracy;
- precision;
- recall;
- F1-score;
- serialized pipeline or model artifact.

An experiment is reproducible only when enough metadata exists to rerun it.

## 16. Save the processed dataset

### Option A:
 Delta Lake

```python
from deltalake import write_deltalake

write_deltalake(
    "data/processed/salaries_delta",
    cleaned,
    mode="overwrite",
)
```

Delta Lake stores a schema and transaction history. Previous versions can be
read using time travel.

### Option B: DVC or lakeFS

Use CSV or Parquet for simple local files, and then version the artifact with:

- [DVC](https://dvc.org/)
- [lakeFS](https://lakefs.io/)

Use Delta Lake for a versioned tabular Delta table. Use DVC or lakeFS when
data files or object-storage data need Git-like version control.

# Part II - MLOps engineering

## 17. Centralize the dataset catalog

Create `confs/data_catalog.yaml`:

Example interface:

```yaml
datasets:
  adult:
    name: census_adult
    source_url: https://archive.ics.uci.edu/ml/machine-learning-databases/adult/adult.data
    raw_path: data/raw/census.csv
    processed_path: data/processed/adult_cleaned.parquet
    delta_path: data/processed/salaries_delta
    target_column: salary
    test_size: 0.20
    random_seed: 42
```

The catalog is the single source of truth for dataset locations and baseline
dataset parameters.

Do not put credentials or secrets in this file. Use environment variables for
credentials and service URLs.

## 18. Build a configuration loader

Create `src/salaries_prediction/io/config_loader.py`.

The loader must:

1. read `confs/data_catalog.yaml`;
2. use OmegaConf;
3. return a usable configuration;
4. raise a clear error for a missing file;
5. raise a clear error for a missing required key;
6. use a default path relative to the project root.

Example interface:

```python
from salaries_prediction.io.config_loader import load_dataset_catalog

catalog = load_dataset_catalog()
adult = catalog.datasets.adult

print(adult.raw_path)
print(adult.target_column)
```

Unit test example:

```python
def test_catalog_loads_adult_settings(tmp_path):
    catalog_file = tmp_path / "catalog.yaml"
    catalog_file.write_text(
        """
datasets:
  adult:
    raw_path: data/raw/adult.csv
    target_column: salary
""".strip()
    )

    catalog = load_dataset_catalog(catalog_file)

    assert catalog.datasets.adult.raw_path == "data/raw/adult.csv"
    assert catalog.datasets.adult.target_column == "salary"
```

## 19. Move notebook logic into modules

| Module | Responsibility |
| --- | --- |
| `commons/constants.py` | Shared constants |
| `commons/utils.py` | Logging and small utilities |
| `io/data_loader.py` | Read or download data |
| `io/config_loader.py` | Load configuration |
| `job/preprocessing.py` | Clean and validate data |
| `job/splitting.py` | Split data reproducibly |
| `job/training.py` | Build and train models |
| `job/evaluation.py` | Calculate and format metrics |

Apply these rules:

- each module has one responsibility;
- functions use explicit inputs and outputs;
- file I/O is not hidden inside model functions;
- notebooks call tested modules;
- notebook code is never the only implementation;
- unit tests cover reusable behavior.

## 20. Add tests

Create unit tests in `tests/unit_tests/`.

Minimum tests:

1. catalog loading;
2. cleaning missing and duplicate values;
3. salary label normalization;
4. schema rejection of invalid data;
5. reproducible train/test splitting;
6. model metric output structure.

Run:

```bash
uv run pytest
```

## 21. Register the model

After the winning run passes validation:

1. confirm the run is reproducible;
2. save the complete preprocessing and model pipeline;
3. register the pipeline in MLflow;
4. use a model stage or alias;
5. record the dataset version and Git commit;
6. document model limitations.

Do not promote a model to production before staging tests pass.

## 22. Prepare a prediction service

A prediction interface must:

- accept a DataFrame or dictionary with all required features;
- validate types and required values;
- apply the saved preprocessing pipeline;
- return a label and optionally a probability;
- never retrain during an inference request;
- include the model version in logs or responses.

Deployment should include:

- health check;
- prediction endpoint;
- input and output schemas;
- clear error handling;
- request logging;
- model metadata.

## 23. Monitoring checklist

| Area | Measure |
| --- | --- |
| Data quality | Missing values and invalid categories |
| Data drift | Feature distribution changes |
| Prediction drift | Output class proportions |
| Model quality | Accuracy, precision, recall, F1-score |
| System health | Latency, errors, and uptime |
| Traceability | Model version, data version, and code commit |

## 24. Final deliverables

Submit:

- [ ] Clean raw and processed datasets
- [ ] Reproducible train/test split
- [ ] Exploration notebook
- [ ] Reusable Python modules
- [ ] `confs/data_catalog.yaml`
- [ ] Configuration loader
- [ ] Unit tests
- [ ] At least two compared models
- [ ] MLflow runs
- [ ] Registered winning model
- [ ] Model comparison report
- [ ] Git commits for each milestone

## 25. Completion criterion

The practical is complete when another person can:

1. clone the repository;
2. synchronize dependencies;
3. load the dataset catalog;
4. recreate the cleaned data;
5. split and train the models;
6. reproduce the reported metrics;
7. open the MLflow UI and identify the winning run;
8. explain how notebook logic was moved into production modules.
