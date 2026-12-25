library(tidyverse)
source("R/helper-functions.R")

url <- "https://earthquake.usgs.gov/fdsnws/event/1/query.csv?starttime=2025-01-01%2000:00:00&endtime=2025-12-31%2023:59:59.999&minmagnitude=4&eventtype=earthquake&orderby=time-asc"

df <- read_csv(url)

df <- df |>
  select(-status, -type)

write_csv(df, "data/earthquake-2025-data.csv")