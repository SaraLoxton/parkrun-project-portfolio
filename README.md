# Parkrun Participation and Movement Analysis

## DATA201, DATA422 – Lab 2 Group D

Members: Jack Bennett, Max Blockley, Sara Loxton & Tingling Hu

## Project Overview:  
This project was developed for the University of Canterbury’s DATA201 course, in collaboration with Puma’s Data Science team, who are exploring opportunities to expand their market among runners in Ōtautahi Christchurch.

The purpose of this project is to produce a clean and reproducible dataset of local Parkrun participation, and to answer key questions about runner behaviour and mobility.

## Repo structure:
project-root/  
├── data_raw/           # Original Parkrun 7z archive (unmodified)  
├── data_clean/         # Extracted and cleaned data files  
├── deliverables/       # Final outputs (e.g., cleaned_parkrun.csv, parkrun_sites.csv)  
├── scripts/            # All R scripts for geocoding, cleaning, and analysis  
├── figures/            # All question outputs from '03_analysis.R' script  
├── reports/            # RMarkdown files or generated PDFs  
├── project_mgmt/       # Trello exports, meeting notes, project documents  
└── README.md           # Project documentation (this file)  


## How to Run the Project:
* Project originally run in R version 4.4.1
* Required packages (tidyverse, janitor, geosphere, widyr, mice, tidygeocoder, ggplot2, etc.), all installed at the top of each of the scripts.
* Running the pipeline:
  1. scripts/00_geocode_sites.R -> builds deliverables/parkrun_sites.csv
  2. scripts/01_extract_data.R -> extracts data from data_raw/data.7z, to data_clean/data
  3. scripts/02_clean_data.R -> cleans and merges raw Parkrun data
  4. scripts/03_analysis.R -> answering the key questions and making the figures
* Note: all scripts assume your working directory is the R Project root.

## Data Sources:
* Original Parkrun results (from the provided 7z archive). 
* Parkrun locations geocoded using OpenStreetMap (via tidygeocoder).  
* parkrun_sites.csv provides the latitude/longitude for the seven Christchurch Parkruns.  
* Each CSV is anonymised (runner names hashed to runner_id). There is a complete csv of runners names to their applicable ID to ensure no duplicates have been made. 

## Reproducibility & Ethics:
* All analyses are reproducible using the included R scripts in the /scripts/ folder.  
* A consistent random seed (set.seed(123456789)) is used throughout to ensure repeatable imputation and sampling results.  
* Runner data were anonymised by converting names to hashed IDs (digest::digest()), ensuring no personal information is identifiable.  
* Geocoding of Parkrun locations was performed using public OpenStreetMap and ArcGIS services via the tidygeocoder package, with adherence to API usage limits and rate-limiting between requests.  
* The project follows the principles of ethical data use and transparency required in academic research.  

## Collaboration & Workflow:
Our team used GitHub for version control and Trello for task coordination.  

* Branching:  
  * main branch holds stable, tested scripts.  
  * Each member created a personal or feature branch (eg,. names or variations of tasks) for their component  
* Roles:  
  * Max — Analysis Questions (1), Methods Log  
  * Jack — Analysis Questions (2), Methods Log
  * Tingling - Trello Management, Analysis Questions (2), Client Report
  * Sara — Repo structure, Data Extraction/Cleaning, README, Analysis Question (1)  
* Meetings:  
  * Weekly lab sessions were used for planning, reviewing progress, and debugging.
  * Meetings were rescheduled to Fridays when multiple members were unavailable on Mondays.

## Summary of findings

- Hagley consistently has the largest pool of unique participants in our 11-week window, making it the strongest location for broad-reach marketing.
- New runners peak early and taper off, after which participation is dominated by returning runners. This suggests an initial influx followed by stable weekly communities.
- Some runners attend more than one Parkrun. The coverage curve shows diminishing returns: a few high-volume sites already cover a large share of the audience; each additional site adds smaller incremental reach.
- The largest concentrations of elite finishes occur at a small number of sites. These sites are recommended for high-performance/athletic positioning.
- The relationship between inter-site distance and the number of shared runners is weakly negative, and not statistically strong with current data. Locality matters, but only modestly.

## Acknowledgements:
We acknowledge the following contributors and resources:  

* University of Canterbury – DATA201 course team for project guidance.   
* Parkrun New Zealand for providing openly accessible event data.  
* OpenStreetMap and ArcGIS for geocoding support.  
* R packages that made this project possible, including:  
  * tidyverse, janitor, geosphere, widyr, tidygeocoder, reshape2, lubridate, readr, digest, mice and ggplot2.  

<br>

Special thanks to Taylor Winter, Pubudu Senanayake, and Sinéad Moylett for teaching DATA201/DATA422.

Thanks also to tutors Kate Truman, George Smith-Kolff, Sara Mann, and Hunter Ludlam for their support throughout the semester.