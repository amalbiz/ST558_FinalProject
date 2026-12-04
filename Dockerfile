# Start with an image that includes R and Plumber.
FROM rstudio/plumber:latest

# Install system dependencies needed by R packages.
RUN apt-get update && apt-get install -y --no-install-recommends \
    make \
    g++ \
    libssl-dev \
    libcurl4-openssl-dev \
    libxml2-dev \
    libicu-dev \
    && rm -rf /var/lib/apt/lists/*

# Install packages used to load the model and make predictions.
RUN R -e "install.packages(c('tidymodels', 'ranger', 'rpart'), repos='https://cloud.r-project.org/'); stopifnot(all(vapply(c('plumber', 'tidymodels', 'ranger', 'rpart'), requireNamespace, logical(1), quietly=TRUE)))"

# Set the working directory inside the container.
WORKDIR /app

# Copy the API and saved model files into the container.
COPY api.R /app/api.R
COPY models/superstore_profit_model.rds /app/models/superstore_profit_model.rds
COPY models/superstore_model_metadata.rds /app/models/superstore_model_metadata.rds

# Document the port used by the API.
EXPOSE 8000

# Load api.R and start the API when the container starts.
ENTRYPOINT ["R", "-e", "pr <- plumber::plumb('/app/api.R'); pr$run(host='0.0.0.0', port=8000)"]