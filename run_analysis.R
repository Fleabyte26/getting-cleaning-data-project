# run_analysis.R
# Getting and Cleaning Data - Course Project
#
# Downloads the UCI HAR (Human Activity Recognition) dataset and:
#   1. Merges the training and test sets into one data set
#   2. Extracts only mean and standard deviation measurements
#   3. Uses descriptive activity names
#   4. Labels the data set with descriptive variable names
#   5. Creates a second, independent tidy data set with the average of
#      each variable for each activity and each subject
#
# Output: tidy_data.txt (written to the working directory)

library(dplyr)

## ---------------------------------------------------------------
## Step 0: Download and unzip the data (skipped if already present)
## ---------------------------------------------------------------

zip_url  <- "https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip"
zip_file <- "UCI_HAR_Dataset.zip"
data_dir <- "UCI HAR Dataset"

if (!file.exists(zip_file)) {
  download.file(zip_url, destfile = zip_file, mode = "wb")
}
if (!dir.exists(data_dir)) {
  unzip(zip_file)
}

## ---------------------------------------------------------------
## Read the metadata: feature names and activity labels
## ---------------------------------------------------------------

features <- read.table(file.path(data_dir, "features.txt"),
                       col.names = c("index", "feature"))

activity_labels <- read.table(file.path(data_dir, "activity_labels.txt"),
                              col.names = c("activity_code", "activity"))

## ---------------------------------------------------------------
## Read the training and test sets
## ---------------------------------------------------------------

x_train <- read.table(file.path(data_dir, "train", "X_train.txt"))
y_train <- read.table(file.path(data_dir, "train", "y_train.txt"),
                      col.names = "activity_code")
subject_train <- read.table(file.path(data_dir, "train", "subject_train.txt"),
                            col.names = "subject")

x_test <- read.table(file.path(data_dir, "test", "X_test.txt"))
y_test <- read.table(file.path(data_dir, "test", "y_test.txt"),
                     col.names = "activity_code")
subject_test <- read.table(file.path(data_dir, "test", "subject_test.txt"),
                           col.names = "subject")

## ---------------------------------------------------------------
## Step 1: Merge the training and the test sets into one data set
## ---------------------------------------------------------------

x_all       <- rbind(x_train, x_test)
y_all       <- rbind(y_train, y_test)
subject_all <- rbind(subject_train, subject_test)

# Name the 561 measurement columns using features.txt
names(x_all) <- features$feature

merged <- cbind(subject_all, y_all, x_all)

## ---------------------------------------------------------------
## Step 2: Extract only the measurements on the mean and standard
##         deviation for each measurement
## ---------------------------------------------------------------

# Keep subject, activity_code, and any feature containing mean() or std()
keep <- grepl("subject|activity_code|mean\\(\\)|std\\(\\)", names(merged))
extracted <- merged[, keep]

## ---------------------------------------------------------------
## Step 3: Use descriptive activity names to name the activities
## ---------------------------------------------------------------

extracted <- extracted %>%
  left_join(activity_labels, by = "activity_code") %>%
  select(subject, activity, everything(), -activity_code)

# Make activity names lowercase and readable, e.g. WALKING_UPSTAIRS -> walkingupstairs
extracted$activity <- tolower(gsub("_", "", extracted$activity))

## ---------------------------------------------------------------
## Step 4: Appropriately label the data set with descriptive
##         variable names
## ---------------------------------------------------------------

new_names <- names(extracted)
new_names <- gsub("^t", "Time", new_names)
new_names <- gsub("^f", "Frequency", new_names)
new_names <- gsub("Acc", "Accelerometer", new_names)
new_names <- gsub("Gyro", "Gyroscope", new_names)
new_names <- gsub("Mag", "Magnitude", new_names)
new_names <- gsub("BodyBody", "Body", new_names)
new_names <- gsub("mean\\(\\)", "Mean", new_names)
new_names <- gsub("std\\(\\)", "StandardDeviation", new_names)
new_names <- gsub("-", "", new_names)
names(extracted) <- new_names

## ---------------------------------------------------------------
## Step 5: Create a second, independent tidy data set with the
##         average of each variable for each activity and subject
## ---------------------------------------------------------------

tidy_data <- extracted %>%
  group_by(subject, activity) %>%
  summarize(across(everything(), mean), .groups = "drop")

write.table(tidy_data, "tidy_data.txt", row.names = FALSE)

message("Done! tidy_data.txt written to ", getwd())
