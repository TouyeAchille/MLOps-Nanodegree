# MLOps Nanodegree

A practical MLOps learning project, from local experimentation to
production-oriented machine learning systems.

## Practical labs

| Lab | Topic | Guide |
| --- | --- | --- |
| TP1 | Git and GitHub collaboration | [Git and GitHub collaboration lab](.github/labs/git-github-collaboration-lab.md) |
| TP2 | Reusable project templating | [MLOps project templating lab](.github/labs/mlops-project-templating-lab.md) |
| Lab 2 | MLOps lifecycle and salary prediction | [MLOps Engineering Lab 2](.github/pratical-labs/ML-Engineering-lab2.md) |

## Learning objectives

By completing the practical labs, you will learn to:

- organize and collaborate on an MLOps repository;
- scaffold reusable Python projects;
- prepare and validate ML data;
- train and compare reproducible models;
- track experiments and registered models;
- move notebook code into tested Python modules;
- separate configuration, code, data, and execution environments.

## Prerequisites

Install and verify:

- Git
- GitHub CLI (`gh`)
- `uv`
- Python 3.11 or newer
- Make
- Docker
- Visual Studio Code

```bash
git --version
gh --version
uv --version
python3 --version
make --version
docker --version
code --version
```

Configure Git:

```bash
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

## Local setup

```bash
git clone <YOUR_REPOSITORY_URL>
cd MLOps-Nanodegree
uv sync
source .venv/bin/activate
```

Open the repository in Visual Studio Code:

```bash
code .
```

## Recommended structure

```text
.
├── confs/
│   └── data_catalog.yaml
├── data/
│   ├── raw/
│   └── processed/
├── notebooks/
│   └── experiments.ipynb
├── src/
│   └── salaries_prediction/
│       ├── commons/
│       ├── io/
│       └── job/
├── tests/
│   ├── unit_tests/
│   ├── integration_tests/
│   └── e2e_tests/
└── .github/pratical-labs/
    └── ML-Engineering-lab2.md
```

## MLOps workflow

```text
Raw data
  -> ingestion
  -> cleaning
  -> validation
  -> train/test split
  -> versioned data artifact
  -> model training
  -> experiment tracking
  -> model registration
  -> deployment
  -> monitoring
```

## Core conventions

- Keep raw data immutable.
- Put reusable logic in `src/salaries_prediction/`.
- Use notebooks for exploration, but not as the only implementation.
- Centralize dataset settings in `confs/data_catalog.yaml`.
- Never commit credentials or secrets.
- Use the same preprocessing pipeline for training and inference.
- Add tests for data, configuration, and pipeline behavior.
- Use Git to trace code changes and the model registry to trace model changes.

## Useful commands

| Goal | Command |
| --- | --- |
| Synchronize dependencies | `uv sync` |
| Activate the environment | `source .venv/bin/activate` |
| Show repository state | `git status` |
| Compare changes | `git diff` |
| Run tests | `uv run pytest` |
| Start the MLflow UI | `mlflow ui --backend-store-uri sqlite:///mlflow.db` |
