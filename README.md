# ST558_FinalProject
# US Superstore Profit Prediction

This project uses the US Superstore dataset to predict profit per order line. It includes a modeling report, a Plumber prediction API, and a saved Docker image for running the API.

## Project Overview

The analysis compares a regression tree and a random forest using six predictors:

- Sales
- Quantity
- Discount
- Product category
- Customer segment
- Region

The data is divided into 70% training and 30% testing sets. Both models are tuned using five-fold cross-validation. Root mean squared error (RMSE) is the primary evaluation metric, with mean absolute error (MAE) also reported.

The selected model is refitted on the full dataset and saved for use by the API. Predictions represent estimated profit in US dollars for an individual order line. Negative values indicate an estimated loss.

## Repository Contents

| File or Folder | Description |
| --- | --- |
| `ST558_FinalProject.qmd` | Data preprocessing, exploratory analysis, model tuning, and evaluation |
| `US Superstore data.xls` | Source dataset |
| `docs/` | Rendered modeling report and supporting files for GitHub Pages |
| `api.R` | Plumber API with project information and prediction endpoints |
| `models/superstore_profit_model.rds` | Saved final model |
| `models/superstore_model_metadata.rds` | Model information, predictor defaults, and categorical levels |
| `Dockerfile` | Configuration used to package the API |

The Docker image archive, `superstore-api.tar`, is provided in the shared Google Drive folder.

## Run the API

Install and open Docker Desktop. Open a Terminal in the folder containing the provided `.tar` file, then load the image:

```bash
docker load -i superstore-api.tar
```

Start the API:

```bash
docker run --rm --name superstore-container -p 127.0.0.1:8000:8000 superstore-api
```

Keep the Terminal running while using the API.

## API Endpoints

| Endpoint | Description |
| --- | --- |
| http://127.0.0.1:8000/info | Project information and modeling report URL |
| http://127.0.0.1:8000/pred | Profit prediction using default inputs |
| http://127.0.0.1:8000/__docs__/ | Interactive documentation for entering predictor values |

The prediction endpoint accepts `sales`, `quantity`, `discount`, `category`, `segment`, and `region`. Omitted inputs use numeric means and categorical modes stored with the model.

## Example Predictions

Open these URLs in a browser while the API is running.

### Default inputs

```text
http://127.0.0.1:8000/pred
```

### Technology order line

```text
http://127.0.0.1:8000/pred?sales=500&quantity=2&discount=0.10&category=Technology&segment=Consumer&region=West
```

### Office Supplies order line

```text
http://127.0.0.1:8000/pred?sales=200&quantity=3&discount=0.40&category=Office%20Supplies&segment=Corporate&region=East
```

Discount is entered as a proportion, so `0.10` represents 10%. Spaces in URL values are encoded as `%20`.

The JSON response includes the predicted profit in US dollars and the model name.

## Stop the API

Run this command in another Terminal:

```bash
docker stop superstore-container
```

## Modeling Report

The Quarto report documents data preparation, exploratory analysis, model selection, and test performance. Its rendered version is available through the repository's GitHub Pages site.

The report can also be reproduced with R, Quarto, and the required R packages installed:

```r
install.packages(
  c("tidyverse", "readxl", "janitor", "tidymodels", "rpart", "ranger", "knitr"),
  repos = "https://cloud.r-project.org/"
)
```

From the repository's main folder, run in the Terminal:

```bash
quarto render ST558_FinalProject.qmd --to html
```

Rendering reruns model tuning and saves the final model files. The Excel dataset must be in the repository's main folder.
