# Script for unpacking the .7z file, unpacks into the data_clean/

#Install and load packages
install.packages("archive", "tidyverse", "tibble", "pillar", "dplyr")

library(archive)
library(tidyverse)
library(tibble)
library(pillar)
library(dplyr)

# Define paths relative to the extract_data folder
raw_7z   <- "project-root/data_raw/data.7z"
cleandir <- "project-root/data_clean"

# Making sure output folder exists, so everything isnt everywhere
dir.create(cleandir, showWarnings = FALSE, recursive = TRUE)

# List files inside the 7z archive
print(archive(raw_7z))

# Extract to data_clean
archive_extract(raw_7z, dir = cleandir)

# Find CSV files inside data_clean
csvs <- list.files(cleandir, pattern = "\\.csv$", full.names = TRUE)
print(csvs)   # this will show you the available CSV names

# Read the first CSV
my_data <- read_csv(character(0))

# Quick peek to make sure everything is correctly done
glimpse(my_data)