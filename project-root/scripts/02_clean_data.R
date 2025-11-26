# Script for tidying the data into a single csv file

#Install and load packages
install.packages("tidyverse", "readr", "stringr", "digest", "mice", "janitor", "lubridate")

library(tidyverse)
library(readr)
library(stringr)
library(digest)
library(mice)
library(janitor)
library(lubridate)

#Setting a unique seed 
set.seed(123456789)

# Making a function to hold all the code
process_file <- function(path) {
  raw <- read_csv(path, show_col_types = FALSE) %>% clean_names()
  
  # Header variants protection
  gender_col <- first(intersect(c("gender","sex"), names(raw)))
  age_col    <- first(intersect(c("age_group","agegroup","age_grp"), names(raw)))
  club_col   <- first(intersect(c("club"), names(raw)))
  time_col   <- first(intersect(c("time","finish_time"), names(raw)))
  name_col   <- first(intersect(c("parkrunner","runner","name"), names(raw)))
  
  if (is.na(gender_col) || is.na(age_col) || is.na(time_col) || is.na(name_col)) {
    stop("Missing expected columns in: ", basename(path),
         "\nHave: ", paste(names(raw), collapse=", "))
  }
  
  cleaned <- raw %>%
    mutate(
      week    = as.numeric(str_extract(basename(path), "\\d+")),
      parkrun = str_remove(basename(path), "_results.*"),
      
      runner  = .data[[name_col]] %>%
        str_replace_all("[\r\n]", " ") %>%
        str_squish() %>%
        str_extract("^[A-Za-z ]+"),
      
      # always create the column; NA when runner missing
      runner_id = if_else(
        is.na(runner) | runner == "",
        NA_character_,
        vapply(tolower(runner), digest, FUN.VALUE = character(1),
               algo = "md5", serialize = FALSE)
      ) %>% str_sub(1, 12),
      
      total_runs = str_extract(.data[[name_col]], "\\d+(?=\\s*parkruns?)") %>% as.numeric(),
      sex        = str_sub(.data[[gender_col]], 1, 1),
      age        = str_extract(.data[[age_col]], "\\d{1,2}") %>% as.numeric() + 2,
      club       = if (!is.na(club_col)) na_if(.data[[club_col]], "") else NA_character_,
      time_sec   = suppressWarnings(as.numeric(ms(str_extract(.data[[time_col]], "\\d{1,2}:\\d{2}"))))
    ) %>%
    select(runner_id, runner, total_runs, week, parkrun, sex, age, club, time_sec)
  
  cleaned
}

# Finding all the files that the data is in
file_list <- list.files("project-root/data_clean/data", full.names = TRUE)
stopifnot(length(file_list) > 0)

parkrun_all <- purrr::map_dfr(file_list, process_file)

# sanity check so you can see the columns exist
message("parkrun_all columns: ", paste(names(parkrun_all), collapse = ", "))


to_impute <- parkrun_all %>%
  select(sex, age, time_sec, total_runs) %>%
  mutate(sex = factor(sex, levels = c("M","F")))

imputed <- mice(data = to_impute, m = 5, maxit = 10, method = "pmm", printFlag = TRUE)
complete_set <- complete(imputed, 1)

parkrun_final <- parkrun_all %>%
  select(runner_id, week, parkrun, club) %>%
  bind_cols(complete_set) %>%
  mutate(time = sprintf("%d:%02d", floor(time_sec / 60), time_sec %% 60)) %>%
  select(runner_id, week, parkrun, sex, age, club, time_sec, total_runs)

# Outputs
write_csv(parkrun_final, "project-root/deliverables/cleaned_parkrun.csv.gz")
write_csv(parkrun_final, "project-root/deliverables/cleaned_parkrun.csv")

runner_lookup <- parkrun_all %>%
  select(runner_id, runner) %>%
  arrange(runner)

# Not overwriting the main dataset
write_csv(runner_lookup, "project-root/deliverables/runner_lookup.csv")