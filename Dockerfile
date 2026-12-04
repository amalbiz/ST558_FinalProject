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
    libuv1-dev \
    && rm -rf /var/lib/apt/lists/*

# Install modeling packages during the image build.
RUN R --vanilla -e "install.packages(c('tidymodels', 'ranger', 'rpart'), repos='https://cloud.r-project.org/')"

# Replace the Plumber installation supplied by the base image.
RUN R --vanilla -e "remove.packages('plumber'); install.packages('plumber', repos='https://cloud.r-project.org/')"

# Verify that all required packages load successfully.
RUN R --vanilla -e "pkgs <- c('plumber', 'tidymodels', 'ranger', 'rpart'); ok <- vapply(pkgs, function(p) { message('Checking: ', p); requireNamespace(p, quietly = FALSE) }, logical(1)); if (!all(ok)) stop('Packages that failed to load: ', paste(pkgs[!ok], collapse = ', '))"

# Set the working directory inside the container.
WORKDIR /app

# Copy the API and saved model files into the container.
COPY api.R /app/api.R
COPY models/superstore_profit_model.rds /app/models/superstore_profit_model.rds
COPY models/superstore_model_metadata.rds /app/models/superstore_model_metadata.rds

# Verify that the API loads during the build without starting a server.
RUN R --vanilla -e "pr <- plumber::plumb('/app/api.R'); print(pr)"

# Document the port used by the API.
EXPOSE 8000

# Start the API in a clean R session.
ENTRYPOINT ["R", "--vanilla", "-e", "pr <- plumber::plumb('/app/api.R'); pr$run(host='0.0.0.0', port=8000)"]

# Examples:
# http://127.0.0.1:8000/info
# http://127.0.0.1:8000/pred
# http://127.0.0.1:8000/pred?sales=500&quantity=2&discount=0.10&category=Technology&segment=Consumer&region=West
