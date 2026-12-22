# What Drives Coffee Quality?

Cupping scores of 1,338 coffees graded by the Coffee Quality Institute (CQI), analysed in R. How much do origin, altitude, processing method, variety and green-bean defects move a coffee's score?

**[Read the full report online](https://lyun59.github.io/coffee-quality-drivers/)**, or the [GitHub version](coffee_quality.md) without the code.

This started as my final project for an R data-analysis course at National Tsing Hua University (spring 2025), written in Chinese. Here I translate it, re-run every number, fix what does not hold, and add the analysis the question needed. The results:

1. **Origin matters most, and most of quality is unexplained.** On held-out Arabica samples, country alone explains 13% of the variation in total score. Adding altitude, processing method, variety, defect count and moisture raises that to 18%.
2. **Processing method barely matters.** It explains 1% of the total. Washed coffees are slightly *sweeter* than naturals (+0.12 points), the reverse of the usual claim, and no more acidic.
3. **Altitude helps at the top.** Holding country and the other factors fixed, only the highest class (strictly hard bean, 1,500 m and above) stands out, at +0.7 points.
4. **The course version's headline model was an identity.** The total score *is* the sum of the ten cupping attributes. Regressing it on seven of them gave an R² of 0.94; with all ten, R² is 1. The useful version is a variance decomposition: clean cup, uniformity and sweetness are a perfect 10 for 86–93% of samples, yet they account for a third of the variance in total score.

<p align="center"><img src="coffee_quality_files/figure-gfm/fig-oos-r2-1.png" width="88%"></p>

## Results at a glance

**What predicts the total score?** Linear models of the total score of Arabica samples, each fitted on 70% of the data and scored on the other 30%, over 200 random splits. Out-of-sample R² compares the test error with that of predicting the training mean.

| Predictors | Out-of-sample R² | 5th–95th percentile | RMSE (points) |
|---|---:|---:|---:|
| Processing method | 1.0% | −1.1% to 2.5% | 2.68 |
| Altitude class | 4.6% | 1.6% to 7.0% | 2.63 |
| Defect count | 5.8% | 2.0% to 8.8% | 2.61 |
| Country | 13.1% | 8.6% to 17.7% | 2.51 |
| All of the above, plus variety and moisture | 18.0% | 12.0% to 23.9% | 2.43 |

Predicting the training mean for every sample gives an RMSE of 2.69 points.

**Takeaways**

- **Origin:** holding the other factors fixed, Ethiopian coffees score 2.7 points above Brazilian ones and Kenyan coffees 1.3 points above. Nicaragua (−2.0), Honduras (−1.6) and Mexico (−0.9) score lower.
- **Defects:** samples with 6–15 defects score about 1 point below those with 5 or fewer, and samples with 16–50 defects about 3 points below. Mexico has by far the fewest low-defect samples (55%, against 77–96% for the other large origins).
- **Processing method:** Brazil mostly dries its coffee; Colombia, Guatemala and Mexico mostly wash it. Naturals have slightly more aftertaste than washed coffees (+0.1 points), but processing method explains almost nothing on its own.
- **The cup that fails:** a weak coffee is usually one where a cup failed on clean cup or uniformity, scored 2 points per cup. All 25 of the largest shortfalls in the attribute model are such coffees.
- **Model choice:** in-sample criteria (adjusted R², AIC, BIC) favor adding squared terms to the attribute model, as the course version did. Out of sample, the plain linear model predicts better (RMSE 0.97 against 1.02).

<p align="center"><img src="coffee_quality_files/figure-gfm/fig-variance-share-1.png" width="88%"></p>

## Contents

1. [Data](#1-data)
2. [Auditing the course version](#2-auditing-the-course-version)
3. [The report](#3-the-report)
4. [Limitations and next steps](#4-limitations-and-next-steps)
5. [Repository layout and reproduction](#5-repository-layout-and-reproduction)

## 1. Data

| | |
|---|---|
| Source | [TidyTuesday coffee ratings](https://github.com/rfordatascience/tidytuesday/tree/main/data/2020/2020-07-07) (7 July 2020), scraped by [James LeDoux](https://github.com/jldbc/coffee-quality-database) from the CQI database |
| Samples | 1,339: 1,311 Arabica and 28 Robusta, from 36 countries |
| Scores | Ten cupping attributes, each out of 10, and their sum, `total_cup_points` |
| Other fields | Country, region, variety, processing method, altitude, defect counts, moisture, bag counts and weights |

- **One sample scores zero on every attribute.** It is a data-entry error and is removed, leaving 1,338.
- **Altitude is missing for 230 samples and impossible for 41 more:** typos such as "1.2" for 1,200 m, feet entered as meters, and lost decimal points ("1901.64" became 190,164 m). These become missing; the samples stay.
- **Robusta is cupped on a different form.** For Robusta, TidyTuesday's `sweetness`, `acidity` and `body` columns hold its *Bitter/Sweet*, *Salt/Acid* and *Mouthfeel* scores. Attribute-level analyses therefore use Arabica only.
- **The data are included** in [`data/`](data/coffee_ratings.csv). TidyTuesday's repository is CC0, and LeDoux's is MIT-licensed.

## 2. Auditing the course version

[`audit/course_version_audit.R`](audit/course_version_audit.R) re-runs the course pipeline exactly as submitted and measures each problem:

1. **The report did not knit on a clean machine.** `theme_set()` ran before any package was loaded, so it only worked where an `.Rprofile` loaded the tidyverse at startup. Elsewhere it stops with `could not find function "theme_set"`.
2. **An altitude filter silently dropped 19% of the data.** `filter(altitude_high_meters < 2500, ...)` also removes rows whose altitude is missing. That removed 252 of the 1,339 samples from *every* later analysis, including 71 of Hawaii's 73.
3. **The zero-score sample stayed in.** On its own it raised the R² of the linear attribute model from 0.884 to 0.937.
4. **The headline R² was an accounting identity.** The course version concluded that its model with squared terms (R² 0.946) explains quality well. But the total is the sum of the ten attributes, and a regression on all ten gives an R² of 1 with every coefficient equal to 1.
5. **The test error was a lottery.** It came from one 70/30 split without a random seed. Over 200 splits, the test MSE of the chosen model ranges from 0.37 to 23.6: the median is 11.1 when the zero-score sample lands in the test set and 0.82 when it does not. The conclusion also reported this MSE as an RMSE.
6. **Model choice was made in-sample.** Out of sample, the plain linear model has the lower error, on both the course sample and the cleaned data.
7. **Some claims did not match the output:**
   - "Processing method does not affect aftertaste": an ANOVA gives p = 0.0007.
   - "SL28 and SL14 are more stable": their interquartile ranges are wider than Bourbon's or Caturra's.
   - "Trade volume does not depend on altitude": the bag totals were computed but never printed.
   - The altitude chart's text described colors and dashed lines that the chart did not use.
8. **Two labels were inaccurate.** The seven quality bands were called SCAA grades, but the SCA's protocol defines four classes, which this version uses. The large Arabica–Robusta gap in sweetness is an artifact of the two cupping forms.

## 3. The report

[`coffee_quality.Rmd`](coffee_quality.Rmd) renders to two versions of the same report:

- [`coffee_quality.md`](coffee_quality.md): readable on GitHub, with the code hidden.
- [`coffee_quality.html`](coffee_quality.html): the full report, with a floating table of contents and folded code. [View it online](https://lyun59.github.io/coffee-quality-drivers/).

Sections:

1. **Data and quality checks:** the four issues above.
2. **Feature engineering:** SCA quality grades, altitude classes (SHB, HB, SH, low), the five largest origins, and defect grades.
3. **Exploratory analysis:** defects by country, attribute distributions by grade, Arabica vs. Robusta, processing methods by country, flavor and body by country and altitude, varieties, aftertaste, altitude and grade.
4. **Regression models:** processing method vs. sweetness and acidity, defect grade, the course version's attribute models, the variance decomposition, and the multi-factor model of origin and processing.
5. **KPIs** with `data.table`: aftertaste by processing method, body by country, and flavor and lot size by altitude class.
6. **Conclusions, limitations**, a table of changes from the course version, and the course reflection (translated).

<p align="center"><img src="coffee_quality_files/figure-gfm/fig-country-effects-1.png" width="88%"></p>

## 4. Limitations and next steps

- **Selection:** CQI grades the coffees that producers and traders choose to submit, and four origins (Mexico, Colombia, Guatemala, Brazil) make up 55% of the data.
- **Missing values:** altitude is missing or implausible for 20% of samples, variety for 17% and processing method for 13%.
- **The cupper is unknown.** The grading partner is a rough proxy, but most partners work in a single country, so its effect is hard to separate from origin.
- **Next steps:** model partner effects with a mixed model, add the harvest year, and test the findings on CQI data collected after 2020.

## 5. Repository layout and reproduction

```
coffee_quality.Rmd             report source
coffee_quality.md              report rendered for GitHub (figures in coffee_quality_files/)
coffee_quality.html            full report: dark theme, folded code
audit/course_version_audit.R   re-runs the course version as submitted and measures each problem
data/coffee_ratings.csv        TidyTuesday coffee ratings, 7 July 2020
style.css                      styling for the HTML report
index.html, .nojekyll          GitHub Pages: index.html redirects to the report
```

Rendering needs R (tested with 4.3), the packages below and pandoc, which ships with RStudio. From the repository root:

```r
install.packages(c("rmarkdown", "tidyverse", "tidytext", "patchwork", "scales",
                   "broom", "ggfortify", "data.table"))

rmarkdown::render("coffee_quality.Rmd", output_format = "all")  # HTML and GitHub versions, about 20 s
source("audit/course_version_audit.R")                           # the audit of the course version
```

All random splits use fixed seeds, so every number reproduces exactly.

Code: MIT License. Data: CC0 (TidyTuesday).
