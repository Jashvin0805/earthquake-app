# Load Packages
library(shiny)
library(leaflet)
library(tidyverse)
library(DT)
library(bslib)
library(markdown)
source("R/helper-functions.R")

# Load Data
earthquake_data <- load_earthquake_data()

ui = navbarPage(
  title = "Earthquake Explorer",
  tabPanel(
    title = "Overview",
    
    fluidRow(
      column(
        width = 8,
        offset = 2,
        h2("Earthquake Explorer: Worldwide Earthquakes in 2025", align = "center"),
        br(),
        p("Welcome to Earthquake Explorer!", align = "center", style = "font-size: 22px"),
        br(),
        p(
          "Explore earthquakes recorded worldwide by the U.S. Geological Survey
          during 2025 with magnitudes of 4.0 or greater. This interactive web
          application lets you see when and where earthquakes occurred
          and explore how their magnitudes and depths varied.", style = "font-size: 16px"
        ),
        br(),
        h3("Questions to Explore"),
        p(
          "1. Where were magnitude 4.0 or greater earthquakes most
          concentrated in 2025?",
          style = "font-size: 16px"
        ),
        p(
          "2. Does the month with the most recorded earthquakes change when the
          minimum magnitude rises from 4.0 to 6.0?",
          style = "font-size: 16px"
        ),
        p(
          "3. How strong is the linear relationship between earthquake depth and
          magnitude in the 2025 USGS records?",
          style = "font-size: 16px"
        ),
        br(),
        h3("Explore the Web Application"),
        p(
          "Data Explorer: Use the filters to find earthquakes, look up individual events
          in the table, compare monthly counts, or see where they occurred on the map.",
          style = "font-size: 16px"
        ),
        p(
          "Results / Findings: See what the data shows about monthly earthquake counts,
          where events clustered, and how depth relates to magnitude.",
          style = "font-size: 16px"
        ),
        br(),
        h3("Data Coverage"),
        p(
          "This dataset includes earthquakes of magnitudes of 4.0 or greater
          recorded worldwide in 2025. It does not include every earthquake
          and it does not contain information regarding casualties or damage.",
          style = "font-size: 16px"
        )
      )
    )
  ),
  tabPanel(
    title = "Data Explorer",
    h2(
      "USGS Earthquake Catalog (2025): Magnitude 4.0 or Greater",
      align = "center"
    ),
    sidebarLayout(
      sidebarPanel(
        dateRangeInput(
          inputId = "date_range",
          label = "Choose a Date Range",
          start = "2025-01-01",
          end = "2025-12-31",
          min = "2025-01-01",
          max = "2025-12-31"
        ),
        selectInput(
          inputId = "country",
          label = "Select Nation Area",
          choices = c("All", sort(unique(earthquake_data$nation_area))),
          selected = "All"
        ),
        selectInput(
          inputId = "region",
          label = "Select Region",
          choices = "All"
        ),
        selectInput(
          inputId = "offset",
          label = "Distance and Direction",
          choices = "All"
        ),
        sliderInput(
          inputId = "magnitude_range",
          label = "Select Magnitude Range",
          min = 4.0,
          max = 8.8,
          value = c(5.2, 7.1),
          step = 0.1
        ),
        sliderInput(
          inputId = "depth_range",
          label = "Select Depth Range (km)",
          min = 0,
          max = 670,
          value = c(128, 300),
          step = 1
        ),
        checkboxGroupInput(
          inputId = "extra_cols",
          label = "Show additional table columns",
          choices = optional_cols,
          selected = character(0)
        )
      ),
      mainPanel(
        tabsetPanel(
          tabPanel(
            title = "Plot",
            br(),
            p(
              "Each bar shows how many earthquakes match your sidebar filters that month.",
              align = "center",
              style = "font-size: 16px"
            ),
            br(),
            plotOutput("plot")
          ),
          tabPanel(
            title = "Data Table",
            br(),
            p(
              "Use the filters below column headings to narrow the table.",
              align = "center",
              style = "font-size: 16px"
            ),
            br(),
            DTOutput("table")
          ),
          tabPanel(
            title = "Map",
            br(),
            p(
              "Zoom in to explore an area, or click a marker to see the details about
              an earthquake.",
              align = "center",
              style = "font-size: 16px"
            ),
            br(),
            leafletOutput("map")
          )
        )
      )
    )
  ),
  tabPanel(
    title = "Results / Findings",
    
    fluidRow(
      column(
        width = 8,
        offset = 2,
        h2("Results / Findings", align = "center"),
        br(),
        h3("Current Data Explorer Filters"),
        br(),
        card(
          textOutput("results_location", inline = TRUE),
          textOutput("results_ranges", inline = TRUE),
          style = "text-align: center; font-size: 16px"
        ),
        br(),
        h3 ("Findings from the Full 2025 Dataset"),
        br(),
        p(
          "1. Where were earthquakes concentrated?",
          style = "font-size: 16px"
        ),
        p(
          "The map shows clusters of recorded earthquakes around the
          Pacific Ocean. The markers are especially dense along the coast of
          South America and the western Pacific near Japan and Indonesia.",
          style = "font-size: 16px"
        ),
        br(),
        p(
          "2. Does the busiest month change if we count only earthquakes of magnitude 6.0
          or greater instead of 4.0 or greater?",
          style = "font-size: 16px"
        ),
        p(
          format_cutoff_findings(earthquake_data),
          style = "font-size: 16px"
        ),
        br(),
        p(
          "3. How strong is the linear relationship between earthquake depth and
          magnitude?",
          style = "font-size: 16px"
        ),
        p(
          format_depth_findings(earthquake_data),
          style = "font-size: 16px"
        ),
        br(),
        h3("Monthly Earthquake Summary"),
        p(
          "This table shows the event count, highest magnitude, and median depth
          for each month in the current selection.",
          style = "font-size: 16px"
        ),
        br(),
        DTOutput("rtable"),
        br(),
        p(
          textOutput("monthly_finding", inline = TRUE),
          align = "center",
          style = "font-size: 16px"
        ),
        br(),
        h3("Magnitude vs. Depth"),
        p(
          "Each point represents one earthquake that matches the current filters.",
          style = "font-size: 16px"
        ),
        br(),
        fluidRow(
          column(
            width = 7,
            value_box(
              title = h4(
                "Line of Best Fit",
                align = "center",
                style = "font-size: 22px"
              ),
              value = p(
                textOutput("regression_equation", inline = TRUE),
                align = "center",
                style = "font-size: 16px"
              )
            )
          ),
          column(
            width = 5,
            value_box(
              title = h4(
                "Fit Summary",
                align = "center",
                style = "font-size: 22px"
              ),
              value = p(
                textOutput("regression_r_squared", inline = TRUE),
                align = "center",
                style = "font-size: 16px"
              ),
              p(
                textOutput("regression_slope", inline = TRUE),
                align = "center",
                style = "font-size: 16px"
              ),
              p(
                textOutput("regression_y_intercept", inline = TRUE),
                align = "center",
                style = "font-size: 16px"
              )
            )
          )
        ),
        plotOutput("rplot")
      )
    )
  ),
  tabPanel(
    title = "About the Project",
    includeMarkdown("about.Rmd")
  )
)

server = function(input, output, session) {
  # -----> Data Explorer Tab
  # -----> Data set Section
  # Returns filtered data for a chosen nation area
  nation_rows <- reactive({
    if (input$country == "All") {
      return(earthquake_data)
    }
    
    output <- earthquake_data |>
      filter(nation_area == input$country)
    
    return(output)
  })
  
  # Filters the data set based on the selected inputs
  filtered_earthquake <- reactive({
    filtered_data <- nation_rows()
    
    if (input$region != "All") {
      filtered_data <- filtered_data |>
        filter(region == input$region)
    }
    
    if (input$offset != "All") {
      filtered_data <- filtered_data |>
        filter(location == input$offset)
    }
    
    filtered_data <- filtered_data |> 
      filter(
        as.Date(time, tz = "UTC") >= input$date_range[1],
        as.Date(time, tz = "UTC") <= input$date_range[2],
        mag >= input$magnitude_range[1],
        mag <= input$magnitude_range[2],
        depth >= input$depth_range[1],
        depth <= input$depth_range[2]
      )
    
    return(filtered_data)
  })
  
  # -----> Filter Section
  # Modifies the region's drop down menu based on the selected nation area
  observeEvent(input$country, {
    regions <- "All"
    
    if (input$country != "All") {
      vals <- nation_rows()
      regions <- sort(unique(vals$region))
      
      if (length(regions) != 1) {
        regions <- c("All", regions)
      }
    }
    
    updateSelectInput(session, "region", choices = regions, selected = regions[1])
    updateSelectInput(session, "offset", choices = "All", selected = "All")
  })
  
  # -----> DT Table Section
  # Modifies the location's drop down menu based on the selected region
  observeEvent(input$region, {
    locations <- "All"
    
    if (input$region != "All") {
      vals <- nation_rows() |>
        filter(region == input$region)
      locations <- sort(unique(vals$location))
      
      if (length(locations) != 1) {
        locations <- c("All", sort(unique(vals$location)))
      }
    }
    
    updateSelectInput(session, "offset", choices = locations, selected = locations[1])
  })
  
  # Output the filtered DT Table
  output$table <- renderDT({
    filtered_earthquake() |>
      format_event_table(input$extra_cols) |>
      datatable(
        filter = "top",
        options = list(dom = "lrtip")
      )
  })
  
  # -----> Plot Section
  output$plot <- renderPlot({
    filtered_earthquake() |>
      mutate(
        month = month(as.Date(time, tz = "UTC"), label = TRUE, abbr = TRUE),
      ) |>
      ggplot(aes(x = month)) +
      geom_bar(fill = "darkcyan") +
      labs(
        title = title_name(input$country),
        x = "Month",
        y = "Number of Earthquakes"
      )
  })
  
  # -----> Map Section
  output$map <- renderLeaflet({
    filtered_earthquake() |>
      leaflet() |>
      addTiles(options = tileOptions(noWrap = TRUE)) |>
      setMaxBounds(lng1 = -180, lat1 = -90, lng2 = 180, lat2 = 90) |>
      setView(lng = 0, lat = 15, zoom = 2) |>
      addCircleMarkers(
        lng = ~longitude,
        lat = ~latitude,
        radius = ~mag * 2,
        color = "orange",
        fillOpacity = 0.65,
        popup = ~paste0(
          "Date / Time (UTC): ", format(time, "%m-%d-%Y %H:%M:%S", tz = "UTC"), "<br>",
          "Place: ", place, "<br>",
          "Location: ", location, "<br>",
          "Region: ", region, "<br>",
          "Nation Area: ", nation_area, "<br>",
          "Magnitude: ", mag, "<br>",
          "Depth (km): ", depth
        )
      )
  })
  
  # -----> Results / Findings Tab
  # -----> Text Output Section
  output$results_location <- renderText({
    selected <- rev(c(input$country, input$region, input$offset))
    
    ans <- format_location(selected)
    
    return(ans)
  })
  
  output$results_ranges <- renderText(({
    format_info(
      input$date_range[1],
      input$date_range[2],
      input$magnitude_range[1],
      input$magnitude_range[2],
      input$depth_range[1],
      input$depth_range[2]
    )
  }))
  
  # -----> DT Table Section
  monthly_summary <- reactive({
    summarize_by_month(filtered_earthquake())
  })
  
  output$rtable <- renderDT({
    monthly_summary()
  })
  
  # -----> Text Output Section
  output$monthly_finding <- renderText({
    format_monthly_findings(monthly_summary())
  })
  
  # -----> Plot Section
  output$rplot <- renderPlot({
    events <- filtered_earthquake()
    fit <- depth_fit()
    
    scatter_plot <- ggplot(events, aes(x = depth, y = mag)) +
      geom_point(color = "steelblue", size = 4.5, alpha = 0.5) +
      labs(
        title = "Magnitude versus Depth (2025)",
        x = "Depth (km)",
        y = "Magnitude"
      )
    
    if (!is.null(fit)) {
      scatter_plot <- scatter_plot +
        geom_abline(
          slope = fit$slope,
          intercept = fit$y_intercept,
          color = "firebrick",
          linewidth = 1.5
        )
    }
    
    return(scatter_plot)
  })
  
  # -----> Value Box 1 Section
  depth_fit <- reactive({
    events <- filtered_earthquake()
    linear_regression(events$depth, events$mag)
  })
  
  # -----> Text Output Section
  output$regression_equation <- renderText({
    format_regression_equation(depth_fit())
  })
  
  # -----> Value Box 2 Section
  # -----> Text Output 1 Section
  output$regression_r_squared <- renderText({
    fit <- depth_fit()
    
    if (is.null(fit) || is.na(fit$r_squared)) {
      return("R-Squared: Unavailable")
    }
    
    return(paste("R-Squared:", round(fit$r_squared, 4)))
  })
  
  # -----> Text Output 2 Section
  output$regression_slope <- renderText({
    fit <- depth_fit()
    
    if (is.null(fit)) {
      return("Slope: Unavailable")
    }
    
    return(
      paste0("Slope: ", round(fit$slope, 6), " per km")
    )
  })
  
  # -----> Text Output 3 Section
  output$regression_y_intercept <- renderText({
    fit <- depth_fit()
    
    if (is.null(fit)) {
      return("y-intercept: Unavailable")
    }
    
    return(
      paste("y-intercept:", round(fit$y_intercept, 6))
    )
  })
}

shinyApp(ui = ui, server = server)