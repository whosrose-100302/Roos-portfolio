############### Running the models ###########

library(tidyverse)
load("data/data_collider.RData")

####### MODEL 1 #######
# estimating on the full data (all gardens included)
# the true causal effect
model_trueCE <- lm(butter ~ flow, data = data_collider)
summary(model_trueCE)

# figure 2
plot <- ggplot(data = data_collider, 
               mapping = aes(x = flow, y = butter))
plot + geom_point()

####### MODEL 2 #######
# subsampling only gardens above a certain vibe score (>50)
subsample <- data_collider |>
  filter(g > 50)
model_collbias <- lm(butter ~ flow, data = subsample)
summary(model_collbias)

# figure 3
# adding an indicator variable for high g
# giving them a one on high_g if g is >50 (quite a high score, i know)
# if else, they get a 0 on high_g
data_collider <- data_collider |>
  mutate(high_g = if_else(g > 50, 1, 0))

plot2 <- ggplot(data = data_collider, 
                mapping = aes(x = flow, y = butter,
                              colour = as.factor(high_g)))
plot2 + geom_point(alpha = 0.6)+
  geom_smooth(method = "lm", se = FALSE)
