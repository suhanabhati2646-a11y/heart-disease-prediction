
library(plumber)
library(caret)

# Load the saved model and training-data structure
model_bundle <- readRDS("heart_logistic_model.rds")

heart_model <- model_bundle$model
predictors <- model_bundle$predictors
prototype <- model_bundle$prototype

#* Enable browser communication
#* @filter cors
function(req, res) {
  
  res$setHeader("Access-Control-Allow-Origin", "*")
  res$setHeader("Access-Control-Allow-Headers", "Content-Type")
  res$setHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
  
  if (req$REQUEST_METHOD == "OPTIONS") {
    res$status <- 200
    return(list())
  }
  
  plumber::forward()
}

#* Check API status
#* @get /health
function() {
  list(status = "API is running successfully")
}

#* Predict heart disease using Logistic Regression
#* @post /predict
#* @parser json
function(req, res) {
  
  input <- req$body
  
  if (is.null(input) || !all(predictors %in% names(input))) {
    res$status <- 400
    return(list(error = "Missing prediction input fields."))
  }
  
  new_data <- prototype
  
  for (column in predictors) {
    
    value <- input[[column]]
    
    if (is.null(value) || length(value) != 1) {
      res$status <- 400
      return(list(error = paste("Invalid value for", column)))
    }
    
    if (is.factor(prototype[[column]])) {
      
      new_data[[column]] <- factor(
        as.character(value),
        levels = levels(prototype[[column]])
      )
      
      if (is.na(new_data[[column]])) {
        res$status <- 400
        return(list(error = paste("Invalid category for", column)))
      }
      
    } else {
      
      new_value <- suppressWarnings(as.numeric(value))
      
      if (is.na(new_value) || !is.finite(new_value)) {
        res$status <- 400
        return(list(error = paste("Invalid number for", column)))
      }
      
      new_data[[column]] <- new_value
    }
  }
  
  prediction <- predict(
    heart_model,
    newdata = new_data,
    type = "raw"
  )
  
  predicted_class <- as.character(prediction[1])
  
  if (predicted_class == "1") {
    result_message <- "The model predicted Heart Disease (Class 1)."
  } else {
    result_message <- "The model predicted No Heart Disease (Class 0)."
  }
  
  list(
    prediction = predicted_class,
    message = result_message
  )
}
