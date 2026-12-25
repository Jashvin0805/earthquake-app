# Load Packages
library(tidyverse)

# Variable Definitions
required_cols <- c("time", "place", "location", "region", "nation_area", "mag", "depth")
optional_cols <- c(
  "Latitude" = "latitude",
  "Longitude" = "longitude",
  "Magnitude Type" = "magType",
  "Stations used for Location" = "nst",
  "Azimuth Gap (°)" = "gap",
  "Distance to Nearest Station (°)" = "dmin",
  "Travel Time RMS (s)" = "rms",
  "Preferred Network" = "net",
  "Last Update" = "updated",
  "Horizontal Error (km)" = "horizontalError",
  "Depth Error (km)" = "depthError",
  "Magnitude Error" = "magError",
  "Stations used for Magnitude" = "magNst",
  "Location Source" = "locationSource",
  "Magnitude Source" = "magSource"
)

# Extract the distance and direction, region, and nation area from the USGS place
# descriptions.
add_location_info <- function(df) {
  offset_pattern <- "^[0-9]+ km [NWSE]+ of "
  area_pattern <- ", [^,]+$"
  
  new_df <- df |>
    mutate(
      location = str_remove(str_extract(place, offset_pattern), " of $"),
      reference_place = str_remove(place, offset_pattern),
      nation_area = str_remove(str_extract(reference_place, area_pattern), "^, "),
      region = str_remove(reference_place, area_pattern),
      location = if_else(is.na(location), "No offset listed", location),
      region = if_else(is.na(region), "No region listed", region),
      nation_area = if_else(is.na(nation_area), "No nation listed", nation_area),
      reference_place = if_else(is.na(reference_place), "No reference place listed", reference_place)
    )
  
  return(new_df)
}

# Load the Earthquake Data
load_earthquake_data <- function() {
  url <- "https://earthquake.usgs.gov/fdsnws/event/1/query.csv?starttime=2025-01-01%2000:00:00&endtime=2025-12-31%2023:59:59.999&minmagnitude=4&eventtype=earthquake&orderby=time-asc"
  
  df <- tryCatch(
    {
      downloaded_data <- read_csv(url)
      
      if (nrow(downloaded_data) == 0) {
        stop("The USGS query returned no earthquake records.")
      }
      
      downloaded_data |>
        select(-status, -type)
    },
    error = function(err) {
      message("Using the saved CSV. ", conditionMessage(err))
      read_csv("data/earthquake-2025-data.csv")
    }
  ) |>
    add_location_info()
  
  return(df)
}

# Title Name for Graph
title_name <- function(country) {
  output <- paste0(
    "Number of Earthquakes ",
    ifelse(country == "All", "", paste0("in ", country, " ")),
    "by Month (2025)"
  )
  
  return(output)
}

# Calculate the event count, highest magnitude, and median depth for each month.
summarize_by_month <- function(events) {
  events |>
    mutate(Month = month(as.Date(time, tz = "UTC"), label = TRUE, abbr = TRUE)) |>
    group_by(Month) |>
    summarize(
      `Event Count` = n(),
      `Highest Magnitude` = ifelse(n() > 0, max(mag), NA_real_),
      `Median Depth (km)` = median(depth)
    ) |>
    ungroup() |>
    arrange(Month)
}

# Turn the selected location filter into a single label for Results and Findings.
format_location <- function(selected) {
  selected <- selected[selected != "All"]
  
  if (length(selected) == 0) {
    return("Location: Worldwide")
  }
  
  return(paste0("Location: ", paste(selected, collapse = ", ")))
}

# Format the selected date, magnitude, and depth range into a single label for
# Results and Findings.
format_info <- function(date_1, date_2, mag_1, mag_2, depth_1, depth_2) {
  dates <- ifelse(
    date_1 == date_2,
    paste0("Dates (UTC): ", date_1),
    paste0("Dates (UTC): ", date_1, " to ", date_2)
  )
  
  magnitudes <- ifelse(
    mag_1 == mag_2,
    paste0(" | Magnitude: ", mag_1),
    paste0(" | Magnitude: ", mag_1, " to ", mag_2)
  )
  
  depths <- ifelse(
    depth_1 == depth_2,
    paste0(" | Depth: ", depth_1),
    paste0(" | Depth: ", depth_1, " to ", depth_2)
  )
  
  return(paste0(dates, magnitudes, depths, " km"))
}

# Tells which month / months has the most number of earthquakes.
format_monthly_findings <- function(events) {
  if (nrow(events) == 0) {
    return("No earthquakes match the current filters.")
  }
  
  monthly_counts <- events |>
    rename(event_count = `Event Count`)
  
  monthly_counts$Month <- month.name[as.integer(monthly_counts$Month)]
  
  highest_count <- max(monthly_counts$event_count)
  busiest_months <- monthly_counts |>
    filter(event_count == highest_count)
  
  if (nrow(busiest_months) == 1) {
    return(
      paste0(
        busiest_months$Month, " had the most recorded earthquakes (",
        highest_count, ")."
      )
    )
  }
  
  return(
    paste0(
      paste(busiest_months$Month, collapse = ", "),
      " had the most recorded earthquakes (",
      highest_count, " each)."
    )
  )
}

# Linear Regression
linear_regression <- function(x, y) {
  # Calculating Slope and Y-Intercept
  if (
    length(x) < 2 ||
    length(y) < 2 ||
    length(x) != length(y) ||
    length(unique(x)) < 2
  ) {
    return(NULL)
  }
  
  new_x <- x - mean(x)
  new_y <- y - mean(y)
  
  slope <- sum(new_x * new_y) / sum(new_x^2)
  y_intercept <- mean(y) - (slope * mean(x))
  
  # Calculating R^2:
  y_predict <- y_intercept + (slope * x)
  squared_error <- sum((y - y_predict)^2)
  total_variation <- sum(new_y^2)
  
  r_squared <- NA_real_
  if (total_variation > 0) {
    r_squared <- 1 - (squared_error / total_variation)
  }
    
  return(list(slope = slope, y_intercept = y_intercept, r_squared = r_squared))
}

# Answering the Overview Questions
# Question 2
format_cutoff_findings <- function(events) {
  summary_4 <- events |>
    filter(mag >= 4) |>
    summarize_by_month()
  
  summary_6 <- events |>
    filter(mag >= 6) |>
    summarize_by_month()
  
  paste(
    "At magnitude 4.0 or greater,",
    format_monthly_findings(summary_4),
    "At magnitude 6.0 or greater,",
    format_monthly_findings(summary_6)
  )
}

# Question 3
format_depth_findings <- function(events) {
  fit <- linear_regression(events$depth, events$mag)
  
  if (is.null(fit) || is.na(fit$r_squared)) {
    return("R-Squared could not be calculated for this dataset.")
  }
  
  percent_explained <- round(100 * fit$r_squared, 2)
  
  paste0(
    "The linear relationship between depth and magnitude was weak. ",
    "Depth explained about ", percent_explained, "% of the variation in recorded magnitude in the full data set. ",
    "The scatter plot below shows the fitted line and R-Squared for the current ",
    "Data Explorer filters, so you can compare your selection with the full-dataset result."
  )
}

# Table for Data Explorer tab
format_event_table <- function(events, extra_cols) {
  output_cols <- c(required_cols, extra_cols)
  
  events |>
    select(all_of(output_cols)) |>
    mutate(time = format(time, "%m-%d-%Y %H:%M:%S", tz = "UTC")) |>
    rename(
      "Date / Time (UTC)" = time,
      "Place" = place,
      "Location" = location,
      "Region" = region,
      "Nation Area" = nation_area,
      "Magnitude" = mag,
      "Depth (km)" = depth
    ) |>
    rename(all_of(optional_cols[optional_cols %in% extra_cols]))
}

# Formatting the regression equation
format_regression_equation <- function(fit) {
  if (is.null(fit)) {
    return("Select events at two or more different depths.")
  }
  
  slope <- round(fit$slope, 6)
  y_intercept <- round(fit$y_intercept, 6)
  
  return(paste0(
    "Predicted Magnitude = ", y_intercept,
    ifelse(slope < 0, " - ", " + "),
    abs(slope), " x depth (km)"
  ))
}