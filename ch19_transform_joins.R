# Ch 19 Joins 

# two types of joins
# mutating joins
#     add new variables to one data frame from matching obs in another
# filtering joins 
#     filter obs from one data frame based on whether they match obs in another

library(tidyverse)
library(nycflights13)

# 19.2 Keys

# primary key -- unique ID each obs 
# compound key -- more than one variable is needed 

# airlines data - two pieces of data
#    carrier code and full name 
#    make primary key
airlines

# airports data -- data on airport, 3 letter airport code
#    faa primary key
airports

# planes data -- tail number
#     tailnum primary key
planes

# weather data -- at origin airport
#    origin and time_hour compound key
weather

# foreign key -- a variable or set of that corresponds to primary key in another table

#     flights$tailnum foreign key, corresponds to primary key planes$tailnum
#     flights$carrier foreign key, corr to primary key airlines$carrier
#     flights$origin foreign key, corr to primary key airports$faa
#     flights$origin and flights$time_hour is compound foreign key
#         corr to compound primary key weather$origin and weather$time_hour

# checking primary keys
#    verify that they uniquely ID each obs 
#    that n does not equal greater than 1

# can use count primary keys, 
planes |> 
  count(tailnum) |> 
  filter(n > 1)

weather |> 
  count(time_hour, origin) |> 
  filter(n > 1)

# check missing values in primary keys
planes |> 
  filter(is.na(tailnum))

weather |> 
  filter(is.na(time_hour) | is.na(origin))

# 19.3 Basic Joins

# left, inner, right, full, semi, anti

# MUTATING JOINS 
#      combo var from 2 df
flights2 <- flights |> 
  select(year, time_hour, origin, dest, tailnum, carrier)
flights2

# LEFT JOIN -- same rows as x, add in additional metadata 
#    ex use left_join to add full airline name to flights2 data
flights2
airlines

flights2 |> 
  left_join(airlines)

#    add in temp and wind speed when plane departed 
flights2 |> 
  left_join(weather |> select(origin, time_hour, temp, wind_speed))

# if left join fails to match a row to x
#    fills in new var with missing NA

#  specify join key? 
#    auto - natural join, does not always work
# JOIN_BY
#    join_by(tailnum) short by joint_by(tailnum == tailnum)

flights2 |> 
  left_join(airports, join_by(dest == faa))

#    right_join --- keeps all rows in y
#    full_join --- all rows in either x or y
#    inner_join --- rows that occur in both x and y


# FILTERING JOINS

#   semi and anti joins 

# semi --- keep all rows in x that have match in y
#   ex use to filter airports data to show just origin airports
airports |> 
  semi_join(flights2, join_by(faa == origin))

# anti ---- return all rows in x that don't have match in y
#  useful for finding missing value that implicit in data 

#     ex find rows that are missing from airports, looking for flights
#        that don't have matching destination airport
flights2 |> 
  anti_join(airports, join_by(dest == faa)) |> 
  distinct(dest)

# 19.4 How do Joins Work

x <- tribble(
  ~key, ~val_x,
  1, "x1",
  2, "x2",
  3, "x3"
)

y <- tribble(
  ~key, ~val_y,
  1, "y1", 
  2, "y2",
  4, "y3"
)

# INNER join -- rows retained if key equal (rows 1 2)
inner_join(x, y)

# OUTER join -- keep observations in at least one df
# left join --- keep all in x, matching NA in y
left_join(x, y)
# right join --- keep all in y, matching NA in x
right_join(x, y)

# FULL join -- all obs that appear in x or y
full_join(x, y)

# Row Matching 
#     --- what if matches to more than 1 row?
#     --- duplicate
y2 <- tribble(
  ~key, ~val_y,
  1, "y1", 
  2, "y2",
  2, "y3"
)
inner_join(x, y2)

# possible problem - many to many join warning

# Filtering Joins 

# Semi Join -- keep row in x that have 1 or more matches in y
#       --- filtering joints never duplicate rows
semi_join(x, y)

# Anti Join -- keeps rows in x that match 0 rows in y
anti_join(x, y)

# 19.5 Non-Equi Joins 

#   --- you can request that R keeps both keys
x |> inner_join(y, join_by(key == key), keep = TRUE)
# key values often different in non-equi joins, so keep

# what if matching when x$key is greater/equal to y$key?
x |> inner_join(y, join_by(key >= key), keep = TRUE)

# FOUR USEFUL TYPES OF NON EQUI JOINS 
# ----- Cross Joins (match every pair of rows)
# ----- Inequality Joins (<, <=, >, >=)
# ----- Rolling Joins (similar to inequality, only find closest match)
# ----- Overlap Joins (designed to work with ranges)

# Cross Joins  --- each output will have nrow(x) * nrow(y)
x |> cross_join(y)
#      - useful for calculating permutations 
#      - want to generate every possible pair of names?
df <- tibble(name = c("John", "Simon", "Tracy", "Max"))
df |> cross_join(df)

# Inequality Joins --- restrict possible matches 
#      - below generates all combinations (not permutations)
df <- tibble(id = 1:4, name = c("John", "Simon", "Tracy", "Max"))
df |> inner_join(df, join_by(id < id))

# Rolling Joins  --- special type inequality, not every row but closest 
#     --- you can turn any inequality join into rolling by adding closest()
x |> left_join(y, join_by(closest(key <= key)))
#     --- useful if two tables of dates that don't line up perfectly

# Overlap Joins --- three helpers, easier to work with intervals
#   between(x, y_lower, y_upper)
#      ---- short for x >= y_lower, x <= y_upper
#   within(x_lower, x_upper, y_lower, y_upper)
#      ---- short for x_lower >= y_lower, x_upper <= y_upper
#   overlaps(x_lower, x_upper, y_lower, y_upper)
#      ---- short for x_lower <= y_upper, x_upper >= y_lower
