In this project, you can find several files and folders.
Firstly, there is a rendered manuscript (PDF). The .qmd file is also available.
There is a .bib file with my reference. Lastly, there is this README.md file.

Then, the folders. In the data folder, you can find the data that was simulated for this project.
In the figures folder, you can find the 3 figures created for this project.
In the R_code folder, you can find all R code needed to generate the data, create the figures, and run the analyses.
In the results_output folder, you can find model output (2 linear regressions), and 2 of the figures that were generated in R.

How do you run everything?
To reproduce the project, you need:
R (version 4.4.2 or later).
RStudio.
Quarto.
A LaTeX installation to render the manuscript as a PDF (for example, TinyTeX).

You also need the following R packages:
tidyverse

Here are the steps to reproduce this entire project:
## How to reproduce the project

### Requirements

- R (version 4.4.2 or later).
- RStudio.
- Quarto.
- A LaTeX distribution, such as TinyTeX.

Here's all the steps needed to fully reproduce this research:
1. Download or clone the project repository.
2. Open the `.Rproj` file in RStudio.
3. Restore the required R packages by running `renv::restore()` in your console
4. Run `data_simulation.R` from the `R_code/` folder to generate the simulated data.
5. Run `analysis_and_figures.R` from the `R_code/` folder to perform the analyses and generate the figures.
6. Render the manuscript by running: `quarto::quarto_render("manuscript.qmd")` in your console.

The rendered PDF, regression output, and figures can be found in their respective folders,
as described above :)