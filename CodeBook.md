# Code Book — Getting and Cleaning Data Course Project

This code book describes the data, variables, and transformations used to
produce `tidy_data.txt` from the UCI Human Activity Recognition (HAR)
Using Smartphones dataset.

## Source Data

- **Original dataset:** Human Activity Recognition Using Smartphones Data Set
- **Description:** http://archive.ics.uci.edu/ml/datasets/Human+Activity+Recognition+Using+Smartphones
- **Download:** https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip

The experiments were carried out with a group of 30 volunteers (ages 19–48).
Each person performed six activities (walking, walking upstairs, walking
downstairs, sitting, standing, laying) wearing a Samsung Galaxy S II
smartphone on the waist. Using the embedded accelerometer and gyroscope,
3-axial linear acceleration and 3-axial angular velocity were captured at a
constant rate of 50 Hz. The obtained dataset was randomly partitioned into
two sets: 70% of the volunteers generated the training data and 30% the
test data.

The signals were pre-processed by the original researchers into 561
features per observation window. Features are normalized and bounded
within [-1, 1], and are therefore **unitless**.

## The Tidy Dataset (`tidy_data.txt`)

- 180 rows: one row for each of the 30 subjects × 6 activities
- 68 columns: `subject`, `activity`, and 66 averaged measurement variables

### Identifier variables

| Variable   | Description                                                        |
|------------|--------------------------------------------------------------------|
| `subject`  | Integer 1–30 identifying the volunteer who carried the smartphone   |
| `activity` | The activity performed: `walking`, `walkingupstairs`, `walkingdownstairs`, `sitting`, `standing`, `laying` |

### Measurement variables

Each of the remaining 66 variables is the **average** (mean), per subject
and activity, of a normalized measurement from the source data. Because the
source measurements are normalized, all values are unitless and bounded
within [-1, 1].

Variable names are built from the following descriptive components:

| Component               | Meaning                                                      |
|-------------------------|--------------------------------------------------------------|
| `Time` / `Frequency`    | Time-domain signal (50 Hz) / frequency-domain signal (FFT)   |
| `Body` / `Gravity`      | Body-motion component / gravitational component of the signal |
| `Accelerometer` / `Gyroscope` | Signal measured by the accelerometer / gyroscope        |
| `Jerk`                  | Jerk signal derived from body linear acceleration and angular velocity |
| `Magnitude`             | Magnitude of the three-dimensional signal (Euclidean norm)   |
| `Mean` / `StandardDeviation` | The mean / standard deviation estimated from the signal window |
| `X` / `Y` / `Z`         | Axis of the 3-axial signal                                   |

Example: `TimeBodyAccelerometerMeanX` is the average of the mean
time-domain body acceleration along the X axis for that subject and
activity. `FrequencyBodyGyroscopeMagnitudeStandardDeviation` is the average
of the standard deviation of the frequency-domain gyroscope signal
magnitude.

The full set of 66 measurement variables covers, for both `Mean` and
`StandardDeviation`:

- `TimeBodyAccelerometer-(X|Y|Z)`
- `GravityAccelerometer-(X|Y|Z)` (time domain)
- `TimeBodyAccelerometerJerk-(X|Y|Z)`
- `TimeBodyGyroscope-(X|Y|Z)`
- `TimeBodyGyroscopeJerk-(X|Y|Z)`
- `TimeBodyAccelerometerMagnitude`, `TimeGravityAccelerometerMagnitude`,
  `TimeBodyAccelerometerJerkMagnitude`, `TimeBodyGyroscopeMagnitude`,
  `TimeBodyGyroscopeJerkMagnitude`
- `FrequencyBodyAccelerometer-(X|Y|Z)`,
  `FrequencyBodyAccelerometerJerk-(X|Y|Z)`,
  `FrequencyBodyGyroscope-(X|Y|Z)`
- `FrequencyBodyAccelerometerMagnitude`,
  `FrequencyBodyAccelerometerJerkMagnitude`,
  `FrequencyBodyGyroscopeMagnitude`,
  `FrequencyBodyGyroscopeJerkMagnitude`

## Transformations

The script `run_analysis.R` performs the following steps:

1. **Download & unzip** the source data (skipped if already present).
2. **Merge** the training and test sets: the 561-feature matrices
   (`X_train.txt`, `X_test.txt`), activity codes (`y_train.txt`,
   `y_test.txt`), and subject identifiers (`subject_train.txt`,
   `subject_test.txt`) are row-bound and then column-bound into a single
   data frame of 10,299 observations.
3. **Extract** only the 66 features whose names contain `mean()` or
   `std()` — i.e. the mean and standard deviation estimates for each
   measurement. (Variables such as `meanFreq()` and angle-vector means are
   excluded, since they are not direct mean/std estimates of a
   measurement.)
4. **Apply descriptive activity names** by joining the activity codes
   against `activity_labels.txt`, then converting the labels to lowercase
   without underscores (e.g. `WALKING_UPSTAIRS` → `walkingupstairs`).
5. **Rename variables descriptively** by expanding abbreviations:
   leading `t` → `Time`, leading `f` → `Frequency`, `Acc` →
   `Accelerometer`, `Gyro` → `Gyroscope`, `Mag` → `Magnitude`,
   `mean()` → `Mean`, `std()` → `StandardDeviation`; the typo `BodyBody`
   in the source names is corrected to `Body`, and dashes are removed.
6. **Summarize** the result by grouping on `subject` and `activity` and
   taking the mean of every measurement column, producing the final
   180 × 68 tidy dataset, written with `write.table(..., row.names = FALSE)`.

## Why the Output Is Tidy

Each row is a single observational unit (one subject performing one
activity), each column is exactly one variable, and the table contains one
type of observational unit — satisfying the tidy data principles from
Hadley Wickham's *Tidy Data* paper, in wide form (which is an accepted
tidy representation for this project).
