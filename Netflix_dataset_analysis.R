# The script loads and cleans the raw Netflix dataset.Filters for movies only (type == "Movie").
# Separates multi-value columns: cast, director, listed_in, country.
# Computes top actors, top directors.
# Calculates and visualizes trends of added movies over time (monthly and yearly).
# All visualizations are created using ggplot2 with clear titles and axes.

# Install packages (if not already installed)
install.packages("dplyr")     # Data manipulation
install.packages("tidyr")     # Splitting and reshaping columns
install.packages("readr")     # Reading CSV files
install.packages("stringr")   # String manipulation
install.packages("ggplot2")   # Data visualization
install.packages("lubridate") # Working with dates

# Load libraries
library(dplyr)
library(tidyr)
library(readr)
library(stringr)
library(ggplot2)
library(lubridate)

# Load the CSV file into R
netflix <- read_csv("netflix_titles.csv")

# Preview the first rows
head(netflix)

# Filter dataset to include only movies
movies <- netflix %>% filter(type == "Movie")

# Preview the first rows
head(movies)

# Data cleaning and transformation (movies only)

# Split multiple actors into separate rows
actors_df <- movies %>%
  filter(!is.na(cast)) %>%
  separate_rows(cast, sep = ",") %>%
  mutate(cast = str_trim(cast))  # Remove spaces



# Split multiple directors into separate rows
directors_df <- movies %>%
  filter(!is.na(director)) %>%
  separate_rows(director, sep = ",") %>%
  mutate(director = str_trim(director))

# Split multiple genres into separate rows
genres_df <- movies %>%
  filter(!is.na(listed_in)) %>%
  separate_rows(listed_in, sep = ",") %>%
  mutate(listed_in = str_trim(listed_in))

# Split multiple countries into separate rows
countries_df <- movies %>%
  filter(!is.na(country)) %>%
  separate_rows(country, sep = ",") %>%
  mutate(country = str_trim(country))

# Analysis and vizualization (movies only)

#Top 10 actors in movies
top_actors <- actors_df %>%
  group_by(cast) %>%
  summarise(total_titles = n()) %>%
  arrange(desc(total_titles)) %>%
  slice_head(n = 10)



ggplot(top_actors, aes(x = reorder(cast, total_titles), y = total_titles)) +
  geom_bar(stat = "identity", fill = "steelblue") +
  coord_flip() +
  labs(title = "Top 10 Actors in Movies",
       x = "Actor",
       y = "Number of Movies") +
  theme_minimal()

#Top 10 directors of movies

top_directors <- directors_df %>%
  group_by(director) %>%
  summarise(total_titles = n()) %>%
  arrange(desc(total_titles)) %>%
  slice_head(n = 10)

ggplot(top_directors, aes(x = reorder(director, total_titles), y = total_titles)) +
  geom_bar(stat = "identity", fill = "darkgreen") +
  coord_flip() +
  labs(title = "Top 10 Directors of Movies",
       x = "Director",
       y = "Number of Movies") +
  theme_minimal()


# Trend of movies added over time (monthly)

# Convert 'date_added' column from text to Date format
# Assumes format like "September 21, 2021"
movies <- movies %>%
  mutate(date_added = mdy(date_added))   


sum(is.na(movies$date_added))

titles_over_time <- movies %>%
  filter(!is.na(date_added)) %>%
  mutate(year_month = floor_date(date_added, unit = "month")) %>%
  group_by(year_month) %>%
  summarise(titles_added = n()) %>%
  arrange(year_month)

ggplot(titles_over_time, aes(x = year_month, y = titles_added)) +
  geom_line(color = "steelblue", size = 1) +
  geom_point(color = "darkblue") +
  labs(title = "Number of Movies Added Over Time (Monthly)",
       x = "Date Added",
       y = "Number of Movies") +
  theme_minimal()

# Trend of movies added per year

titles_per_year <- movies %>%
  filter(!is.na(date_added)) %>%
  mutate(year_added = year(date_added)) %>%
  group_by(year_added) %>%
  summarise(titles_added = n()) %>%
  arrange(year_added)

ggplot(titles_per_year, aes(x = year_added, y = titles_added)) +
  geom_line(color = "orange", size = 1) +
  geom_point(color = "red") +
  labs(title = "Number of Movies Added per Year",
       x = "Year Added",
       y = "Number of Movies") +
  theme_minimal()



