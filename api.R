install.packages("plumber")
library(plumber)
library(tidymodels)
library(ranger)
library(rpart)

# Load the fitted workflow and its metadata once when the API starts.
profit_model <- readRDS("models/superstore_profit_model.rds")
model_info <- readRDS("models/superstore_model_metadata.rds")

# These contain numeric means and the most common categorical values
# calculated from the full dataset in your QMD.
defaults <- model_info$defaults
category_levels <- model_info$categorical_levels


#* Information about the project
#* @get /info
function() {
  list(
    name = "Amal Mathew Joshy",
    website = "https://amalbiz.github.io/ST558_FinalProject/",
    model = model_info$model_name,
    purpose = "Predict profit per order line in the US Superstore dataset."
  )
}


#* Predict profit for one order line
#* @param sales Sales amount in US dollars
#* @param quantity Number of units
#* @param discount Discount proportion, such as 0.20 for 20 percent
#* @param category Furniture, Office Supplies, or Technology
#* @param segment Consumer, Corporate, or Home Office
#* @param region Central, East, South, or West
#* @get /pred
function(
    res,
    sales = defaults$sales,
    quantity = defaults$quantity,
    discount = defaults$discount,
    category = defaults$category,
    segment = defaults$segment,
    region = defaults$region
) {
  
  # URL inputs arrive as text, so convert numeric inputs.
  numeric_inputs <- suppressWarnings(
    c(
      sales = as.numeric(sales),
      quantity = as.numeric(quantity),
      discount = as.numeric(discount)
    )
  )
  
  # Reject missing, nonnumeric, or infinite numeric values.
  if (length(numeric_inputs) != 3 ||
      any(!is.finite(numeric_inputs))) {
    res$status <- 400
    return(list(
      error = "Sales, quantity, and discount must each be one finite number."
    ))
  }
  
  # Check reasonable input ranges.
  # Fractional quantity is allowed because the required mean default
  # may not be a whole number.
  if (numeric_inputs["sales"] < 0 ||
      numeric_inputs["quantity"] <= 0 ||
      numeric_inputs["discount"] < 0 ||
      numeric_inputs["discount"] > 1) {
    res$status <- 400
    return(list(
      error = paste(
        "Sales must be nonnegative, quantity must be positive,",
        "and discount must be between 0 and 1."
      )
    ))
  }
  
  # Check categorical values against the levels used during training.
  categorical_inputs <- list(
    category = category,
    segment = segment,
    region = region
  )
  
  for (variable in names(categorical_inputs)) {
    value <- categorical_inputs[[variable]]
    
    if (length(value) != 1 ||
        is.na(value) ||
        !(value %in% category_levels[[variable]])) {
      res$status <- 400
      return(list(
        error = paste0(
          "Invalid ", variable, ". Choose: ",
          paste(category_levels[[variable]], collapse = ", "),
          "."
        )
      ))
    }
  }
  
  # Build one predictor row with the same column types as training.
  new_order <- tibble(
    sales = unname(numeric_inputs["sales"]),
    quantity = unname(numeric_inputs["quantity"]),
    discount = unname(numeric_inputs["discount"]),
    category = factor(category, levels = category_levels$category),
    segment = factor(segment, levels = category_levels$segment),
    region = factor(region, levels = category_levels$region)
  )
  
  # Predict using the saved workflow.
  prediction <- predict(profit_model, new_data = new_order)
  
  list(
    predicted_profit_usd = round(prediction$.pred[[1]], 2),
    model = model_info$model_name
  )
}

# Run API first..
# Three example prediction calls (change port if needed):
# 1. http://127.0.0.1:20526/info
# 2. http://127.0.0.1:20526/pred?sales=500&quantity=2&discount=0.10&category=Technology&segment=Consumer&region=West
# 3. http://127.0.0.1:20526/pred?sales=200&quantity=3&discount=0.40&category=Office%20Supplies&segment=Corporate&region=East