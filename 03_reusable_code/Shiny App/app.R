
# packages
library(shiny)
library(ggplot2)
library(dplyr)
library(bslib)


# the visuals (colours and font, yippy)
theme <- bs_theme(version = 5, primary = "#298DA8",
                      base_font = font_google("Merriweather"),
                      heading_font = font_google("Merriweather"))

# the user interface
# titlepanel is the titelpage, h3 is a heading, p is a paragraph (actual text)
ui <- navbarPage(title = "Berksons paradox",
                 theme = theme,
                 # the header lets me control font sizes
                 header = tags$head(tags$style(HTML("body {font-size: 14px;}
                 h2 {font-size: 22px; color: #0E3039}
                 h3 {font-size: 18px; color: #0E3039}
                 p {line-height: 1.5; color: #0E3039}"))),
                 
        #Page 1: explain Berksons paradox
        tabPanel(title = "Introduction",
                 h3("What is Berkson's paradox?"),
                 p("In Berksons paradox, we obtain contradictory estimates,
                          depending on whether or not we control for a certain variable.
                          Controlling for a covariate here means sampling units with
                          a certain value on that covariate. Contradictory in this
                          case means that we find an effect with one way of sampling,
                          and no effect/a flipped effect with another way of sampling."),
                 h3("Our model in a DAG"),
                 p("The causal effect we're interested in is the effect of flower size (flow) 
                          on the number of butterflies (butter). 
                          Flow positively affects g: the bigger the flowers in a
                          garden, the better the vibes. Flow positively affects 
                          butter: the bigger the flowers in a garden, the more
                          butterflies there are. Butter positively affects g: 
                          the more butterflies in a garden, the better the vibes
                          of the garden. This scenario this assumes both big flowers
                          and butterflies are pleasant to be around, of course. 
                          The collider garden vibes (g) is affected by both flow and butter.
                          As we know, conditioning on a collider can open up a
                          non-causal, or spurious association between two variables.
                          We don't want to condition on colliders."),
                 plotOutput("dag_plot", height = "350px", width = "600px")),
        # Page 2: explore the sampling process
        tabPanel(title = "Sampling",
        h2("Explore the sampling process"),
        p("Change the cut-off value of g for the gardens we sample
                   to see how sampling affects the observed relationship."),
        # i want a slider to control a cut-off value for g on the sampled gardens
        sliderInput(inputId = "cutoff",
               label = "Select gardens based on their score on g",
               min = 30, max = 55, value = 30, step = 5, width = "70%"),
        # i want to put the slider and the scatterplot next to each other
        # so you can see them both without having to scroll down
        # left column
        fluidRow(column(width = 3, 
                        h4("Sample information"),
                        textOutput("sample_size"),
                        br(),
                        h4("Estimated effect"),
                        textOutput("regression_result")),
        # right column
                column(width = 6,
                       plotOutput("garden_plot", height = "400px")))))

 
#the server
server <- function(input, output, session) {
    
      # set the seed so we always get the same data
      set.seed(100302)
      # 5000 observations
      n <- 5000
      # flower size
      flow <- rnorm(n, mean = 10, sd = 1)
      # butterflies
      butter <- 0.4 * flow + rnorm(n, mean = 0, sd = 0.5)
      # the gardens overall vibe
      g <- 3.5 * flow + 2.5 * butter + rnorm(n, mean = 0, sd = 0.1)
      
      # here, researchers are interested in the effect of flower size (flow)
      # on the number of butterflies (butter) in gardens. 
      # the collider here is garden vibes (g)
      # putting it in one dataframe
      gardens <- data.frame(flow, butter, g)
      
      # now, we make sure that the slider actually changes which gardens
      # are sampled
      # reactive means it is reactive to what someone changes on the slider
      sampled_gardens <- reactive({
        # if the slider is at thirty, give the full dataset, gardens
        if (input$cutoff == 30) {
          gardens
        } else {
        # otherwise, we filter gardens with a g above the cutoff 
          gardens |>
            filter(g > input$cutoff)
        }
        
      })
      
      # i want to be able to show the sample size selected
      # so, it's the number of rows in the sampled_gardens object
      output$sample_size <- renderText({
        paste("Number of gardens in sample:",
              nrow(sampled_gardens()))
        
      })
      
      # i want to create the scatterplot that shows the different 
      # effects you find in different subpopulations
      
      # scatterplot of flower size and number of butterflies
      # renderPlot() makes a plot
      output$garden_plot <- renderPlot({
        ggplot(data = sampled_gardens(),
               mapping = aes(x = flow, y = butter)) +
          geom_point(alpha = 0.7, size = 2.5, colour = "#7CCADF") +
          geom_smooth(method = "lm", colour = "#0E3039", se = FALSE) +
          labs(title = "Flower size and number of butterflies",
               x = "Flower size (flow)", y = "Number of butterflies (butter)") +
          theme_minimal(base_size = 11)
      }, res = 96)
        
      # the DAG that visualizes our model
      output$dag_plot <- renderPlot({
        
        ggplot() +
          # arrows between the variables, geom_segment() draws line between
          # points in a two-dimensional space
          geom_segment(aes(x = 1.65, y = 2.5, xend = 2.35, yend = 2.5),
                       arrow = grid::arrow(length = grid::unit(0.3, "cm")),
                       linewidth = 1.2) +
          
          geom_segment(aes(x = 1.3, y = 2.1, xend = 1.8, yend = 1.1),
                       arrow = grid::arrow(length = grid::unit(0.3, "cm")),
                       linewidth = 1.2) +
          
          geom_segment(aes(x = 2.7, y = 2.1, xend = 2.2, yend = 1.1),
                       arrow = grid::arrow(length = grid::unit(0.3, "cm")),
                       linewidth = 1.2) +
          
          # flower size
          # not entirely sure what the label.padding does, but it works
          geom_label(aes(x = 1, y = 2.5, label = "Flower size\n(flow)"),
                     fill = "#174F5E", color = "white", size = 5,
                     fontface = "bold",
                     label.padding = grid::unit(0.4, "lines")) +
          
          # butterflies
          geom_label(aes(x = 3, y = 2.5, label = "Butterflies\n(butter)"),
                     fill = "#174F5E",color = "white", size = 5,
                     fontface = "bold",
                     label.padding = grid::unit(0.4, "lines")) +
          
          # g
          geom_label(aes(x = 2, y = 0.7, label = "Garden vibes\n(g)"),
                     fill = "#0E3039",color = "white",size = 5,
                     fontface = "bold",
                     label.padding = grid::unit(0.4, "lines")) +
          
          # plot dimensions
          xlim(0, 4) +
          ylim(0, 3.2) +
          
          theme_void()
        
      })
        
      
      # estimate the regression coefficient for flow -> butter
      # in the selected sample
      # i take the regression coefficient of interest, the second one
      # (the first one is the intercept), and round it off to 3 digits
      # then add the true causal effect as well
      output$regression_result <- renderText({
        model <- lm(butter ~ flow, data = sampled_gardens())
        estimated_effect <- round(coef(model)[2], 3)
        paste("True causal effect: 0.396",
              "| Estimated effect in selected sample:",
              estimated_effect)
        
      })
      
      
}


# launch the app??
shinyApp(ui = ui, server = server)

