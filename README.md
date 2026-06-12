# Getting and Cleaning Data — Course Project

This repository contains my solution to the Johns Hopkins *Getting and
Cleaning Data* course project on Coursera. The goal is to collect, work
with, and clean the UCI Human Activity Recognition (HAR) Using Smartphones
dataset, producing a tidy dataset ready for later analysis.

## Files in This Repository

| File             | Purpose                                                              |
|------------------|----------------------------------------------------------------------|
| `run_analysis.R` | The complete analysis script — downloads the data and produces `tidy_data.txt` |
| `CodeBook.md`    | Describes the source data, every variable in the output, and all transformations performed |
| `tidy_data.txt`  | The final tidy dataset (180 rows × 68 columns)                       |
| `README.md`      | This file                                                            |

## How to Run

1. Open R (4.0+ recommended) with the `dplyr` package installed
   (`install.packages("dplyr")` if needed).
2. Set your working directory to this repository's folder.
3. Run:

   ```r
   source("run_analysis.R")
   ```

The script will download and unzip the source data automatically the first
time it runs (the download is ~60 MB, so the first run takes a minute or
two), then write `tidy_data.txt` to the working directory. Subsequent runs
skip the download.

## How the Script Works

`run_analysis.R` is a single, self-contained script that performs the five
required steps in order:

1. **Merges the training and test sets** — reads the feature matrices,
   activity codes, and subject IDs from both the `train/` and `test/`
   folders, binds them by rows, and combines everything into one data
   frame (10,299 observations of 561 features, plus subject and activity).
2. **Extracts mean and standard deviation measurements** — keeps only the
   66 features whose original names contain `mean()` or `std()`.
3. **Applies descriptive activity names** — replaces numeric activity
   codes (1–6) with readable labels like `walking` and `standing` via a
   join on `activity_labels.txt`.
4. **Labels variables descriptively** — expands the original terse feature
   names (e.g. `tBodyAcc-mean()-X` becomes `TimeBodyAccelerometerMeanX`).
5. **Creates the tidy summary** — groups by subject and activity and
   computes the average of every measurement, yielding 180 rows
   (30 subjects × 6 activities) and writing the result to
   `tidy_data.txt`.

Full details of every variable and transformation are in
[`CodeBook.md`](CodeBook.md).

## Reading the Output Back into R

```r
tidy <- read.table("tidy_data.txt", header = TRUE)
View(tidy)
```
