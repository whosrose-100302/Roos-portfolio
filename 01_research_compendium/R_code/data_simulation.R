########### simulating data ###########

library(tidyverse)

set.seed(100302) 
n <- 5000 
flow <- rnorm(n, 10, 1)
butter <- 0.4*flow + rnorm(n,0,0.5)
g <- 3.5*flow + 2.5*butter + rnorm(n,0,0.1)

data_collider <- data.frame(flow, butter, g)

# saving the data as a data.frame
# this dataframe can also be found in the folder data
# save(data_collider, file = "data_collider.Rdata")