# CH 27 Field Guide to Base R (Program)

library(tidyverse)

# 27.2 Selecting Multiple Elements with []
#    --- [ used to extract sub-components from vectors and df

#  Vector positive integers 
x <- c("one", "two", "three", "four", "five")
x[c(3, 2, 5)]

# Vector negative integers 
x[c(-1, -3, -5)]

# Logical Vector
x <- c(10, 3, NA, 5, 8, 1, NA)
x[!is.na(x)]
x[x %% 2 == 0]

# Character Vector
x <- c(abc = 1, def = 2, xyz = 5)
x[c("xyz", "def")]

# Nothing   (returns complete x)
x[]

# 27.3 Selecting Single Element with $ and [[]]

# 27.4 Apply Family

# 27.5 Loops 
#    -- building block of iteration 