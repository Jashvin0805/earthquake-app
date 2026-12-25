# Earthquake Explorer - Global Earthquake Analysis

## Author

- **Name:** Jashvin Reddy Gundala
- **Email:** [gundala2@illinois.edu](mailto:gundala2@illinois.edu)
- **Course:** STAT 440: Statistical Data Management

## Purpose

Earthquake Explorer is a Shiny app for exploring earthquakes recorded worldwide in 2025. It shows where earthquakes were concentrated, whether the busiest month changed when the minimum magnitude increased from 4.0 to 6.0, and how closely earthquake depth and magnitude were related.

## Project Links

- [Earthquake Explorer - Shiny App](https://01a26d9b-1438-5e47-8f04-9492fc427f6d.share.connect.posit.cloud/)
- [Earthquake Explorer - Quarto Presentation](https://01a26dad-d89a-52eb-de3d-a64e2480bb71.share.connect.posit.cloud/)

## Data

The U.S. Geological Survey (USGS) Earthquake Catalog provided the data. The saved CSV contains 18,302 earthquakes of magnitude 4.0 or greater recorded from January 1 through December 31, 2025.

Each row represents one earthquake. The main fields are the time (UTC), place description, latitude, longitude, magnitude, and depth in kilometers. The app uses the place description to build the location filters. The file does not include casualty or damage information.

## Features

- **Data Explorer** shows matching earthquakes in a monthly bar chart, a searchable table, and an interactive map. Use the sidebar filters to narrow the records shown in the plot, table, and interactive map.
- **Results / Findings** presents three findings from the full 2025 data set. It also shows the monthly summary and a magnitude-versus-depth scatter plot with a line of best fit. These update when you change the sidebar filters in the **Data Explorer** tab.

## How to use Earthquake Explorer

1. Open **Data Explorer** and use the sidebar to narrow the records by date, location, magnitude, or depth.

2. Open **Data Table** to browse matching records. Use the boxes below the column headings to search within specific columns. Select **Show additional table columns** to see more details.

3. Open **Plot** to see how many matching earthquakes were recorded each month.

4. Open **Map** to see where the selected earthquakes occurred. Zoom in to explore an area or click a marker to see details about an event.

5. Open **Results / Findings** to read what the full 2025 data set shows. The monthly table summarizes the earthquakes that match the **Data Explorer** filters, and the scatter plot shows how depth and magnitude are related for those same events.

## Packages Used

- **shiny** builds the app and updates what users see when they change a filter.
- **tidyverse** is used to load, organize, filter, and summarize the data. It includes **ggplot2**, which creates the bar chart and scatter plot.
- **DT** displays the tables and adds column filters.
- **leaflet** displays the interactive map and marker popups.
- **bslib** provides the cards that display the current filters and regression results.
- **markdown** helps Shiny display the About page.

## References

- U.S. Geological Survey (USGS): [Earthquake Catalog](https://earthquake.usgs.gov/earthquakes/search/), [CSV Field Definitions](https://earthquake.usgs.gov/earthquakes/feed/v1.0/csv.php) and [Query for the 2025 Earthquake Data Set](https://earthquake.usgs.gov/fdsnws/event/1/query.csv?starttime=2025-01-01%2000:00:00&endtime=2025-12-31%2023:59:59.999&minmagnitude=4&eventtype=earthquake&orderby=time-asc)
- [Shiny for R Cheatsheet](https://shiny.posit.co/r/articles/start/cheatsheet/)
- [Leaflet for R Documentation](https://rstudio.github.io/leaflet/reference/index.html)
- [DT for R Documentation](https://rstudio.github.io/DT/)
- [Base R Documentation for `tryCatch()` and Error Handling function](https://stat.ethz.ch/R-manual/R-devel/library/base/html/conditions.html)
