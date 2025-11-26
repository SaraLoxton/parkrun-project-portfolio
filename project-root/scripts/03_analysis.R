# Script for running the analysis for Puma's questions

#install and load relevant packages
install.packages("tidyverse")
install.packages("tidygeocoder")
install.packages("geosphere")
install.packages("widyr")
install.packages("janitor")
install.packages("dplyr")
install.packages("reshape2")
install.packages("readr")
install.packages("gt")
install.packages("webshot2")

library(tidyverse)
library(tidygeocoder)
library(geosphere)
library(widyr)
library(janitor)
library(dplyr) 
library(reshape2)
library(readr)
library(gt)
library(webshot2)

# Read the data 
df_people <- read_csv("project-root/deliverables/cleaned_parkrun.csv", show_col_types = FALSE) %>%
  clean_names()

sites <- read_csv("project-root/deliverables/parkrun_sites.csv", show_col_types = FALSE)

conflicts()

out_dir <- file.path("project-root", "figures")
if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)

####################################Maxs Work#############################################
### 1) Which Parkrun provides the best marketing opportunity with the largest number of people?

# Find the number of unique people at the parkrun differant park run 
parkrun_summary <- df_people %>%
  group_by(parkrun) %>%
  summarise(num_people = n_distinct(runner_id)) %>%
  arrange(desc(num_people))

# Show results
print(parkrun_summary)

# find parkrun with most people
best_marketing <- slice(parkrun_summary, 1)
print(best_marketing)

#graph showing people per parkrun location 
ggplot(parkrun_summary, aes(x = reorder(parkrun, num_people), y = num_people)) +
  geom_col(fill = "blue") +
  coord_flip() +
  labs(title = "People per Parkrun",
       x = "Parkrun Location",
       y = "Number of People") +
  theme_minimal(base_size = 12)

#Saving the ggplot to the project-root/figures folder
ggsave(file.path(out_dir, "q1_fig_people_per_parkrun.png"),
       width = 7, height = 4.5, dpi = 300, units = "in")


#####################################Jacks Work############################################
### 2) Do new people come each week or is it always the same people?

# Convert numeric columns
df_events <- df_people %>%
  mutate(
    week = as.integer(week),
    total_runs = as.integer(total_runs),
    time_sec = as.numeric(time_sec)
  )

# Sync up all different park runs to the same week - starting with week 1 as the lowest numbered week for all locations
week_lookup <- df_events %>%
  distinct(week) %>%
  arrange(week) %>%
  mutate(global_week = row_number())

# Join new week count to dataframe
df_events <- df_events %>% left_join(week_lookup, by = "week")

# find the first week each runner went to a park run
first_week <- df_events %>%
  group_by(runner_id) %>%
  summarise(first_week = min(global_week, na.rm = TRUE), .groups = "drop")

# find the number of new runners each week
weekly_new <- first_week %>%
  group_by(first_week) %>%
  summarise(new_runners = n()) %>%
  arrange(first_week)

# plot new runners joining over time
ggplot(weekly_new, aes(x = first_week, y = new_runners)) +
  geom_line(color = "blue", size = 1) +
  geom_point(color = "red", size = 2) +
  labs(
    title = "Number of New Runners Joining Each Week (All Parkruns Combined)",
    x = "Week",
    y = "Number of New Runners"
  ) +
  theme_minimal(base_size = 14)

ggsave(file.path(out_dir, "q2_fig_weekly_new_runners.png"),
       width = 7, height = 4.5, dpi = 300, units = "in")

### 3) Do people move between Parkruns? If you advertise at fewer places, will you still reach other locations?

# Count how many runners have attended more than one Parkrun
runner_sites <- df_events %>%
  group_by(runner_id) %>%
  summarise(num_parkruns = n_distinct(parkrun), .groups = "drop")

movement_summary <- runner_sites %>%
  summarise(
    total_runners = n(),
    moved_between = sum(num_parkruns > 1),
    pct_moved = 100 * moved_between / total_runners
  )

print(movement_summary)

# find coverage per event
coverage <- df_events %>%
  group_by(parkrun) %>%
  summarise(unique_runners = n_distinct(runner_id)) %>%
  arrange(desc(unique_runners))

total_unique <- df_events %>% summarise(total = n_distinct(runner_id)) %>% pull(total)

coverage <- coverage %>%
  mutate(
    cumulative_runners = cumsum(unique_runners),
    pct_of_total = cumulative_runners / total_unique * 100,
    rank = row_number()
  )

print(coverage)

# Graph the coverage per event
ggplot(coverage, aes(x = rank, y = pct_of_total)) +
  geom_line() +
  geom_point(size = 3) +
  labs(
    title = "Reach of Advertising vs. Number of Parkruns",
    x = "Number of Parkruns Advertised At",
    y = "Cumulative % of All Runners Reached (%)"
  ) +
  theme_minimal()

ggsave(file.path(out_dir, "q3_fig_coverage_vs_num_sites.png"),
       width = 7, height = 4.5, dpi = 300, units = "in")

###############################################################################
#Tingling Work
### 4) If Puma want to target elite runners, where should they focus their efforts?

# We define the top 5% fastest finishers at each site as elite runners
# Calculate the 5% time threshold for each parkrun
elite_by_site <- df_people %>%
  group_by(parkrun) %>%
  summarise(
    cutoff_time = quantile(time_sec, probs = 0.05, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  left_join(df_people, by = "parkrun") %>%
  mutate(is_elite = ifelse(time_sec <= cutoff_time, 1, 0)) %>%
  group_by(parkrun) %>%
  summarise(
    num_elite = sum(is_elite, na.rm = TRUE),
    total_runners = n_distinct(runner_id),
    elite_share = num_elite / total_runners,
    .groups = "drop"
  ) %>%
  arrange(desc(num_elite))

# Identify the top three parkrun sites with the most elite runners
top3 <- elite_by_site %>%
  slice_max(num_elite, n = 3)
print(top3)

#Q4, saving tibble as image
top3_table <- gt(top3) %>%
  tab_header(
    title = "Top 3 Parkrun Sites with the Most Elite Runners"
  )

gtsave(
  top3_table,
  filename = file.path(out_dir, "q4_table_top3_elite_parkruns.png")
)


### 5) How many runners are consistent, and is consistency different across locations?
median_runs <- median(df_people$total_runs, na.rm = TRUE)
df_people <- df_people %>%
  mutate(consistent_runner = ifelse(total_runs >= median_runs, 1, 0))

consistency_summary <- df_people %>%
  #Group data by parkrun_name to separate calculations for each location
  group_by(parkrun) %>%
  #Summarise statistics for each location
  summarise(
    total_runners = n_distinct(runner_id),
    consistent_runners = n_distinct(runner_id[consistent_runner == 1]),
    .groups = "drop"
  ) %>%
  #Calculate consistency rate
  mutate(consistency_rate = consistent_runners / total_runners) %>%
  #Sort results by consistency rate in descending order
  arrange(desc(consistency_rate))
print(consistency_summary)

#q5, saving tibble as png
consistency_table <- gt(consistency_summary) %>%
  tab_header(
    title = "Consistancy Rates of Runners for each Location"
  )

gtsave(
  consistency_table,
  filename = file.path(out_dir, "q5_table_consistency.png")
)

##############################################################################
#Sara
### 6) Does the distance between Parkrun locations predict the amount of mixing between those locations?
### Compute pairwise distances between sites, this section needs the libraries geosphere and reshape2
coords <- sites %>% select(longitude, latitude)

# distance matrix (km)
dist_matrix <- distm(coords, fun = distHaversine) / 1000

rownames(dist_matrix) <- sites$parkrun_name
colnames(dist_matrix) <- sites$parkrun_name

# tidy long form (convert factors to characters)
dist_long <- melt(dist_matrix, varnames = c("parkrun1","parkrun2"), value.name = "distance_km") %>%
  mutate(
    parkrun1 = as.character(parkrun1),
    parkrun2 = as.character(parkrun2)
  ) %>%
  filter(parkrun1 < parkrun2)

head(dist_long)


### Measure “mixing of people” between sites, this section need's the library widyr
# Running the read_csv again to keep the original col_names

mixing_long <- df_people %>%
  distinct(runner_id, parkrun) %>% 
  pairwise_count(parkrun, runner_id, sort = TRUE) %>% 
  rename(parkrun1 = item1, parkrun2 = item2, shared_runners = n)


### Join distances and mixing
analysis_df <- dist_long %>%
  inner_join(mixing_long, by = c("parkrun1","parkrun2"))

head(analysis_df)

### Analyse relationship, this section needs the library ggplot2
ggplot(analysis_df, aes(x = distance_km, y = shared_runners)) +
  geom_point(size=3, alpha=0.7) +
  geom_smooth(method = "lm", se = TRUE, colour="blue") +
  labs(
    title = "Does distance predict mixing between Parkruns?",
    x = "Distance between Parkruns (km)",
    y = "Shared Runners"
  )

ggsave(file.path(out_dir, "q6_fig_distance_vs_mixing.png"),
       width = 7, height = 4.5, dpi = 300, units = "in")

model <- lm(shared_runners ~ distance_km, data = analysis_df)
summary(model)

#small summary for later: There is a weak negative trend (greater distance -> fewer shared runners), but the effect is small and not statistically significant with the current data.
###########################################################################
save(parkrun_summary, weekly_new, consistency_summary, analysis_df, coverage, elite_by_site, median_runs, num_consistent,
     file = "analysis_results.RData")

getwd()
