library(here)
library(dplyr)

# *******************************************************
# SECTION 1: Set Local Details
# *******************************************************
# Load connection details
source(here("ConnectionDetails.R"))

# where should the results and logs go?
outputFolder <- file.path(here(), "results_custom_analyses")

if (!dir.exists(outputFolder)) {
  dir.create(outputFolder)
}

# minimum cell count
minCellCount <- 30

# *******************************************************
# SECTION 2: Run the package
# *******************************************************
connection = DatabaseConnector::connect(connectionDetails = connectionDetails)

timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
logFile <- file.path(outputFolder, paste("log_custom_analyses_", timestamp,".txt", sep = ''))

ParallelLogger::clearLoggers()
ParallelLogger::addDefaultFileLogger(logFile)
ParallelLogger::addDefaultErrorReportLogger(file.path(outputFolder, "errorReportR.txt"))

analysisDetails <- read.csv(
  file = file.path(here(), "custom_analyses", "custom_analysis_details.csv"),
  na.strings = ""
)

# Generate Main Analyses
mainAnalysisIds <- analysisDetails$analysis_id

mainSqls <- lapply(mainAnalysisIds, function(analysisId) {
  list(
    analysisId = analysisId,
    sql = SqlRender::readSql(file.path(here(), "custom_analyses/sql", paste(analysisId, "sql", sep = ".")))
  )
})

analysisCount <- length(mainSqls)
analysisMessage <- paste(analysisCount, "analyses.")
ParallelLogger::logInfo(paste("Running",analysisMessage))

results <- list()

totalStart <- Sys.time()

for (mainSql in mainSqls) {
  start <- Sys.time()
  ParallelLogger::logInfo(
    sprintf(
      "Analysis %d (%s) -- START",
      mainSql$analysisId,
      analysisDetails$analysis_name[analysisDetails$analysis_id == mainSql$analysisId]
    )
  )
  tryCatch({
    analysisId <- as.character(mainSql$analysisId)
    results[[analysisId]] <- DatabaseConnector::renderTranslateQuerySql(
      connection = connection,
      sql = mainSql$sql,
      errorReportFile = file.path(
        outputFolder,
        paste0("customAnalysisError_", mainSql$analysisId, ".txt")
      ),
      cdmDatabaseSchema = cdmDatabaseSchema
    )
    endTime <- Sys.time()
    delta <- endTime - start
    analysisId <- as.integer(mainSql$analysisId)
    ParallelLogger::logInfo(sprintf(
      "[Main Analysis] [COMPLETE] %d (%f %s)",
      as.integer(mainSql$analysisId),
      delta,
      attr(delta, "units")
    ))
  },
  error = function(e) {
    print(e)
  }
  )
}

totalDelta <- Sys.time() - totalStart
ParallelLogger::logInfo(sprintf("[Total Runtime] %f %s", totalDelta, attr(totalDelta, "units")))

## disconnect
DatabaseConnector::disconnect(connection = connection)

## merge dbs
results_output <- results %>%
  lapply(function(df) dplyr::mutate(df, dplyr::across(dplyr::starts_with("STRATUM"), as.character))) %>%
  dplyr::bind_rows() %>%
  dplyr::filter(COUNT_VALUE >= minCellCount)

## write results to csv
write.csv(results_output,
          file = file.path(outputFolder, "custom_analyses_results.csv"),
          na = "",
          row.names = FALSE
)

## zip everything together
zip(
  zipfile = file.path(outputFolder, paste0("Results_Custom_Analyses_", databaseId, ".zip")),
  files = list.files("results_custom_analyses", recursive = TRUE, full.names = TRUE)
)