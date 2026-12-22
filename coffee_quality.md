What Drives Coffee Quality?
================
Pei-Yun (Doris) Lee
Course project, spring 2025 · revised December 2026

- [Summary](#summary)
- [Data](#data)
  - [Data quality checks](#data-quality-checks)
- [Feature engineering](#feature-engineering)
  - [Cleaning](#cleaning)
  - [Quality grade](#quality-grade)
  - [Altitude class](#altitude-class)
  - [Origin](#origin)
  - [Defect grade](#defect-grade)
- [Exploratory analysis](#exploratory-analysis)
  - [Defects by country](#defects-by-country)
  - [Attribute scores by grade](#attribute-scores-by-grade)
  - [Arabica vs. Robusta](#arabica-vs-robusta)
  - [Processing methods by country](#processing-methods-by-country)
  - [Flavor and body by country and
    altitude](#flavor-and-body-by-country-and-altitude)
  - [Flavor by variety](#flavor-by-variety)
  - [Aftertaste: linear or quadratic?](#aftertaste-linear-or-quadratic)
  - [Altitude and total score](#altitude-and-total-score)
  - [Quality grade by altitude class](#quality-grade-by-altitude-class)
- [Regression models](#regression-models)
  - [Does processing change sweetness or
    acidity?](#does-processing-change-sweetness-or-acidity)
  - [Defect grade and total score](#defect-grade-and-total-score)
  - [Total score from the cupping
    attributes](#total-score-from-the-cupping-attributes)
  - [Why the R-squared is so high](#why-the-r-squared-is-so-high)
  - [What explains quality beyond the cupping
    form](#what-explains-quality-beyond-the-cupping-form)
- [KPIs](#kpis)
  - [Aftertaste by processing method](#aftertaste-by-processing-method)
  - [Body by country](#body-by-country)
  - [Flavor and lot size by altitude
    class](#flavor-and-lot-size-by-altitude-class)
- [Conclusions](#conclusions)
- [Limitations and next steps](#limitations-and-next-steps)
- [Appendix A: Changes from the course
  version](#appendix-a-changes-from-the-course-version)
- [Appendix B: Course reflection (June
  2025)](#appendix-b-course-reflection-june-2025)
  - [Motivation](#motivation)
  - [Highlights and disappointments](#highlights-and-disappointments)
  - [Programming background](#programming-background)
  - [R compared with those languages](#r-compared-with-those-languages)
  - [Using this course in the future](#using-this-course-in-the-future)
  - [Functions used and how often](#functions-used-and-how-often)
  - [Effort by section](#effort-by-section)
- [Acknowledgements](#acknowledgements)
- [References](#references)

# Summary

The Coffee Quality Institute (CQI) grades coffee by *cupping*: a
licensed taster scores ten attributes of the brewed coffee, and the ten
scores add up to a total out of 100. This report uses 1,339 CQI-graded
samples, published as a TidyTuesday dataset, to ask which recorded
factors move that total: origin, altitude, processing method, variety
and green-bean defects.

- **Origin matters most, and most of the variation is unexplained.** On
  held-out data, country alone explains about 13% of the variation in
  the total score of Arabica coffees. Altitude, processing method,
  variety, defect count and moisture together raise that to about 18%.
- **Processing method barely matters.** It explains about 1% of the
  total score. Washed coffees are not more acidic than naturals, and
  they are slightly *sweeter*, the reverse of the common belief.
- **Altitude helps, mostly at the top.** The total rises about 0.7
  points for each doubling of altitude. Holding country and the other
  factors fixed, only the highest class (SHB, 1,500 m and above) stands
  out, at +0.7 points.
- **Defects cost points.** Samples with 6–15 defects (G-2) score about 1
  point below those with 5 or fewer (G-1), and samples with 16–50
  defects (G-3) about 3 points below.
- **A few bad cups separate the weak coffees.** Clean cup, uniformity
  and sweetness are scored cup by cup, and 86–93% of samples get a
  perfect 10 on each. Yet these three account for a third of the
  variance in total score.

This is a revised version of my final project for an R data-analysis
course at National Tsing Hua University (spring 2025). Besides
translating it from Chinese, I checked every claim against the data and
fixed what did not hold: the
[changes](#appendix-a-changes-from-the-course-version) are listed at the
end.

**Keywords:** coffee grading, cupping scores, processing method, feature
engineering, regression, data visualization

# Data

The data are the [TidyTuesday coffee
ratings](https://github.com/rfordatascience/tidytuesday/tree/main/data/2020/2020-07-07)
of 7 July 2020, which James LeDoux scraped from the CQI database. Each
row is one sample graded by a CQI-licensed cupper.

    [1] 1339   43

<div class="kable-table">

| species |    n |
|:--------|-----:|
| Arabica | 1311 |
| Robusta |   28 |

</div>

<div class="kable-table">

| total_cup_points | species | country_of_origin | variety | processing_method | altitude_mean_meters | aroma | flavor | aftertaste | acidity | body | balance | uniformity | clean_cup | sweetness | cupper_points |
|---:|:---|:---|:---|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 90.58 | Arabica | Ethiopia | NA | Washed / Wet | 2075 | 8.67 | 8.83 | 8.67 | 8.75 | 8.50 | 8.42 | 10 | 10 | 10 | 8.75 |
| 89.92 | Arabica | Ethiopia | Other | Washed / Wet | 2075 | 8.75 | 8.67 | 8.50 | 8.58 | 8.42 | 8.42 | 10 | 10 | 10 | 8.58 |
| 89.75 | Arabica | Guatemala | Bourbon | NA | 1700 | 8.42 | 8.50 | 8.42 | 8.42 | 8.33 | 8.42 | 10 | 10 | 10 | 9.25 |
| 89.00 | Arabica | Ethiopia | NA | Natural / Dry | 2000 | 8.17 | 8.58 | 8.42 | 8.42 | 8.50 | 8.25 | 10 | 10 | 10 | 8.67 |
| 88.83 | Arabica | Ethiopia | Other | Washed / Wet | 2075 | 8.25 | 8.50 | 8.25 | 8.50 | 8.42 | 8.33 | 10 | 10 | 10 | 8.58 |

</div>

The 43 columns fall into six groups:

| Group | Columns |
|----|----|
| Cupping scores | `aroma`, `flavor`, `aftertaste`, `acidity`, `body`, `balance`, `uniformity`, `clean_cup`, `sweetness`, `cupper_points`, and their total `total_cup_points` |
| Green-bean grading | `category_one_defects`, `category_two_defects`, `quakers`, `moisture`, `color` |
| Origin and producer | `species`, `variety`, `country_of_origin`, `region`, `farm_name`, `lot_number`, `owner`, `owner_1`, `producer`, `company`, `mill`, `in_country_partner` |
| Processing and certification | `processing_method`, `certification_body`, `certification_address`, `certification_contact`, `ico_number`, `expiration`, `unit_of_measurement`, `bag_weight`, `number_of_bags` |
| Dates | `harvest_year`, `grading_date` |
| Altitude | `altitude` (as entered), `altitude_low_meters`, `altitude_high_meters`, `altitude_mean_meters` |

## Data quality checks

Four features of the data shape everything that follows.

**1. The total is the sum of the ten attribute scores.** The two differ
by at most 0.05 points for all but two samples:

<div class="kable-table">

| samples | within_0.05 | largest_gap |
|--------:|------------:|------------:|
|    1339 |        1337 |         0.5 |

</div>

A regression of the total on its own attributes therefore measures an
accounting identity, not a relationship (see [Why the R-squared is so
high](#why-the-r-squared-is-so-high)).

**2. One sample scores zero on everything.** It is a data-entry error,
not a coffee, so it is removed.

<div class="kable-table">

| total_cup_points | species | country_of_origin | aroma | flavor | aftertaste | acidity | body | balance | uniformity | clean_cup | sweetness | cupper_points |
|---:|:---|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 0 | Arabica | Honduras | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

</div>

**3. Altitude is often missing or impossible.**

<div class="kable-table">

| missing | below_100m | from_2500m |
|--------:|-----------:|-----------:|
|     230 |         19 |         22 |

</div>

<div class="kable-table">

| country_of_origin | altitude     | altitude_mean_meters |
|:------------------|:-------------|---------------------:|
| Kenya             | -1           |                    1 |
| Brazil            | 1            |                    1 |
| Brazil            | 1.2          |                   12 |
| Mexico            | 12oo         |                   12 |
| Brazil            | 11000 metros |                11000 |
| Nicaragua         | 1100.00 mosl |               110000 |
| Guatemala         | 190164       |               190164 |
| Guatemala         | 1901.64      |               190164 |

</div>

The values below 100 m are mostly typos such as “1.2” or “12oo” for
1,200 m. The values from 2,500 m up include feet entered as meters
(3,280 ft is 1,000 m) and lost decimal points (“1901.64” became 190,164
m). They are set to missing rather than dropped. The course version
filtered on altitude, which also removed every sample with *no* altitude
(including 71 of the 73 samples from Hawaii) from all later analyses.

**4. Robusta is cupped on a different form.** CQI grades Robusta on a
separate cupping form. When the two tables were merged, TidyTuesday’s
[cleaning
script](https://github.com/rfordatascience/tidytuesday/tree/main/data/2020/2020-07-07#cleaning-script)
renamed Robusta’s *Salt/Acid* score to `acidity`, *Bitter/Sweet* to
`sweetness` and *Mouthfeel* to `body`. Those three columns therefore
measure different things for the two species. Robusta is also only 28 of
the 1,339 samples, so the attribute-level analyses below use Arabica
only.

# Feature engineering

## Cleaning

                samples with_valid_altitude 
                   1338                1067 

## Quality grade

The course version split the total into seven bands and called them SCAA
grades. The Specialty Coffee Association’s cupping protocol uses four
classes: 90–100 *outstanding*, 85–89.99 *excellent* and 80–84.99 *very
good* (all three are specialty coffee), and below 80, *below specialty
quality*. This version uses the SCA classes.

<div class="kable-table">

| grade                  |    n |
|:-----------------------|-----:|
| Below specialty (\<80) |  186 |
| Very good (80–84.99)   | 1046 |
| Excellent (85–89.99)   |  105 |
| Outstanding (90+)      |    1 |

</div>

## Altitude class

Central American exporters grade beans by altitude: beans grown higher
mature more slowly and are denser, or “harder”. With the course
version’s cut-offs:

<div class="kable-table">

| altitude_class |   n |
|:---------------|----:|
| Low            | 303 |
| SH             | 246 |
| HB             | 138 |
| SHB            | 380 |
| Unknown        | 271 |

</div>

## Origin

The five largest origins keep their names; every other country becomes
“Other”.

<div class="kable-table">

| top_country |   n |
|:------------|----:|
| Mexico      | 236 |
| Colombia    | 183 |
| Guatemala   | 181 |
| Brazil      | 132 |
| Taiwan      |  75 |
| Other       | 531 |

</div>

## Defect grade

Green coffee is also graded by counting defective beans in a sample:
category 1 defects (severe, such as fully black or sour beans), category
2 defects (such as broken or insect-damaged beans) and quakers (unripe
beans that stay pale when roasted). The course version graded the total
count from G-1 to G-5:

<div class="kable-table">

| grade                  | G-1 | G-2 | G-3 | G-4 | Unknown |
|:-----------------------|----:|----:|----:|----:|--------:|
| Below specialty (\<80) |  95 |  58 |  29 |   4 |       0 |
| Very good (80–84.99)   | 848 | 167 |  30 |   0 |       1 |
| Excellent (85–89.99)   |  91 |  13 |   1 |   0 |       0 |
| Outstanding (90+)      |   1 |   0 |   0 |   0 |       0 |

</div>

No sample has more than 80 defects, so G-5 is empty.

# Exploratory analysis

## Defects by country

<img src="coffee_quality_files/figure-gfm/fig-defects-country-1.png" width="100%" />

<div class="kable-table">

| top_country | g1    |
|:------------|:------|
| Taiwan      | 96.0% |
| Colombia    | 87.9% |
| Other       | 80.8% |
| Brazil      | 79.5% |
| Guatemala   | 77.3% |
| Mexico      | 54.7% |

</div>

Every origin has mostly low-defect samples, but Mexico has the lowest
G-1 share by far, at 55%. That could reflect lower quality, but also
local conditions or how strictly the beans were sorted before grading.

## Attribute scores by grade

<img src="coffee_quality_files/figure-gfm/fig-attributes-grade-1.png" width="100%" />

The better the grade, the tighter the distributions and the fewer the
outliers. Below-specialty coffees have long tails in clean cup,
uniformity and sweetness. These three are scored cup by cup (each of
five cups earns 2 points), so one bad cup costs two points. To tell
apart coffees of a similar grade, look at these three first. [Why the
R-squared is so high](#why-the-r-squared-is-so-high) measures how much
they matter.

## Arabica vs. Robusta

The two species dominate the world coffee trade.

<div class="kable-table">

| attribute     | mean_Arabica | mean_Robusta | median_Arabica | median_Robusta |
|:--------------|-------------:|-------------:|---------------:|---------------:|
| sweetness     |         9.91 |         7.68 |          10.00 |           7.75 |
| body          |         7.52 |         7.51 |           7.50 |           7.67 |
| balance       |         7.52 |         7.54 |           7.50 |           7.67 |
| uniformity    |         9.84 |         9.90 |          10.00 |          10.00 |
| clean_cup     |         9.84 |         9.93 |          10.00 |          10.00 |
| flavor        |         7.52 |         7.63 |           7.58 |           7.71 |
| acidity       |         7.54 |         7.66 |           7.50 |           7.71 |
| aroma         |         7.57 |         7.70 |           7.58 |           7.67 |
| aftertaste    |         7.40 |         7.56 |           7.42 |           7.67 |
| cupper_points |         7.50 |         7.76 |           7.50 |           7.83 |

</div>

<img src="coffee_quality_files/figure-gfm/fig-species-1.png" width="100%" />

On the other nine attributes the two species are within 0.3 points of
each other, with Robusta slightly higher on most. The large gap is
sweetness: about 9.9 for Arabica against 7.7 for Robusta. That gap comes
from the forms, not the coffee. Arabica’s sweetness counts sweet cups,
and is a perfect 10 for 93% of samples. Robusta’s “sweetness” is its
Bitter/Sweet score, rated like the quality attributes. Means and medians
agree closely, so outliers do not drive these comparisons.

## Processing methods by country

<img src="coffee_quality_files/figure-gfm/fig-processing-mix-1.png" width="100%" />

Colombia, Guatemala and Mexico mostly wash their coffee. Brazil mostly
uses the natural (dry) process, and Taiwan has the most varied mix.

## Flavor and body by country and altitude

<img src="coffee_quality_files/figure-gfm/fig-flavor-body-1.png" width="100%" />

<div class="kable-table">

| flavor_min | flavor_max | body_min | body_max |
|-----------:|-----------:|---------:|---------:|
|       7.26 |       7.74 |     7.22 |      7.7 |

</div>

Mean flavor and body stay within a narrow band (about 7.2–7.8 points)
for every origin and altitude class with at least five samples, and
Mexico’s row is consistently near the bottom. Within the five largest
origins, altitude shows no consistent pattern: in Mexico, Colombia and
Guatemala the SHB cell is not the best for flavor. The high SHB value
for “Other” pools several countries, so it mixes origin with altitude.
The [multi-factor model](#what-explains-quality-beyond-the-cupping-form)
separates the two.

## Flavor by variety

<img src="coffee_quality_files/figure-gfm/fig-variety-1.png" width="100%" />

<div class="kable-table">

| variety | n | median_flavor | iqr_flavor | main_origins |
|:---|---:|---:|---:|:---|
| Catimor | 20 | 7.67 | 0.27 | China, Thailand |
| SL14 | 17 | 7.67 | 0.34 | Uganda |
| Caturra | 255 | 7.58 | 0.33 | Colombia, Guatemala |
| Yellow Bourbon | 35 | 7.58 | 0.29 | Brazil, Taiwan |
| Bourbon | 226 | 7.50 | 0.34 | Guatemala, Brazil |
| Catuai | 74 | 7.50 | 0.25 | Honduras, Brazil |
| Hawaiian Kona | 44 | 7.50 | 0.42 | United States (Hawaii) |
| Mundo Novo | 33 | 7.50 | 0.25 | Brazil, Mexico |
| Other | 108 | 7.50 | 0.42 | Tanzania, United Republic Of, Mexico |
| Typica | 211 | 7.42 | 0.41 | Mexico, Taiwan |

</div>

Catimor and SL14 have the highest median flavor (7.67), but they are
also among the smallest groups (20 and 17 samples). The medians of all
ten varieties lie between 7.42 and 7.67, so variety on its own is a weak
signal. Robusta is left out: 25 of its 28 samples have no variety
recorded.

## Aftertaste: linear or quadratic?

<div class="kable-table">

| fit       | r.squared | sigma |      AIC |
|:----------|----------:|------:|---------:|
| linear    |     0.660 | 1.567 | 5003.042 |
| quadratic |     0.669 | 1.547 | 4969.474 |

</div>

<img src="coffee_quality_files/figure-gfm/fig-aftertaste-1.png" width="100%" />

The quadratic fit is concave: it falls below the straight line at both
ends. Around an aftertaste of 6.5, one more point of aftertaste goes
with about 8 more total points; around 8, with only about 5. The
improvement over the straight line is statistically clear (AIC falls by
34) but small (R² of 0.669 against 0.660). The scattered low totals in
the middle of the range are coffees with a failed cup on clean cup or
uniformity, which no curve in aftertaste can capture. This chart was
added after the regressions below found that squared terms improve the
in-sample fit.

## Altitude and total score

<div class="kable-table">

| species |    n | points_per_doubling |  p_value | correlation |
|:--------|-----:|--------------------:|---------:|------------:|
| Arabica | 1047 |               0.684 | 5.00e-07 |       0.155 |
| Robusta |   20 |               1.000 | 2.39e-01 |       0.276 |

</div>

<img src="coffee_quality_files/figure-gfm/fig-altitude-1.png" width="100%" />

Arabica’s total rises about 0.7 points for each doubling of altitude
(blue line). Cooler highland nights slow ripening, which is the usual
explanation. Robusta’s line (orange) rests on only 20 samples, and its
slope is not distinguishable from zero. The correlation is modest:
altitude is one factor among several.

## Quality grade by altitude class

<img src="coffee_quality_files/figure-gfm/fig-grade-altitude-1.png" width="100%" />

The single outstanding sample comes from the SHB class, which also has
the largest share of excellent coffee and the smallest share below
specialty. But most samples in every class are very good (80–84.99), so
altitude does not decide the grade on its own.

The 28 Robusta samples all come from outside the five largest origins:

<div class="kable-table">

| country_of_origin |   n |
|:------------------|----:|
| India             |  13 |
| Uganda            |  10 |
| Ecuador           |   2 |
| United States     |   2 |
| Vietnam           |   1 |

</div>

# Regression models

## Does processing change sweetness or acidity?

Coffee guides often say that natural (dry-processed) coffees taste
fuller and sweeter, while washed coffees taste cleaner and more acidic.
Here is a test on the Arabica samples with a known method, with natural
as the baseline:

<div class="kable-table">

| outcome | term | estimate | std.error | statistic | p.value |
|:---|:---|---:|---:|---:|:---|
| sweetness | (Intercept) | 9.82000 | 0.0293 | 335.000 | \<0.001 |
| sweetness | processing_methodPulped natural / honey | 0.18100 | 0.1280 | 1.420 | 0.157 |
| sweetness | processing_methodSemi-washed / Semi-pulped | 0.13300 | 0.0687 | 1.930 | 0.053 |
| sweetness | processing_methodWashed / Wet | 0.11600 | 0.0336 | 3.450 | \<0.001 |
| acidity | (Intercept) | 7.55000 | 0.0197 | 384.000 | \<0.001 |
| acidity | processing_methodPulped natural / honey | -0.01280 | 0.0855 | -0.149 | 0.881 |
| acidity | processing_methodSemi-washed / Semi-pulped | -0.00777 | 0.0460 | -0.169 | 0.866 |
| acidity | processing_methodWashed / Wet | -0.02320 | 0.0225 | -1.030 | 0.303 |

</div>

<div class="kable-table">

| outcome   | r.squared | F_test_p_value | nobs |
|:----------|----------:|:---------------|-----:|
| sweetness |  0.011300 | 0.0051         | 1133 |
| acidity   |  0.000989 | 0.7728         | 1133 |

</div>

Washed coffees score 0.12 points *higher* on sweetness than naturals (p
\< 0.001), the opposite of the claim, and no method differs from natural
on acidity. The sweetness difference is statistically clear but tiny:
processing explains about 1% of the variation in sweetness, and less
than 0.1% in acidity. Arabica’s sweetness is also a poor measure of how
sweet a coffee tastes: it records whether each of five cups tasted
sweet, and is 10 for most samples. The data give no support to “naturals
are sweeter, washed coffees are more acidic”. Origin and altitude could
hide such effects, which is why the [multi-factor
model](#what-explains-quality-beyond-the-cupping-form) below includes
them.

## Defect grade and total score

<div class="kable-table">

| term            | estimate | std.error | statistic | p.value |
|:----------------|---------:|----------:|----------:|:--------|
| (Intercept)     |    82.50 |    0.0797 |   1040.00 | \<0.001 |
| defect_gradeG-2 |    -1.09 |    0.1840 |     -5.93 | \<0.001 |
| defect_gradeG-3 |    -2.92 |    0.3400 |     -8.59 | \<0.001 |
| defect_gradeG-4 |    -8.02 |    1.2800 |     -6.24 | \<0.001 |

</div>

<div class="kable-table">

| r.squared | adj.r.squared | F_test_p_value | nobs |
|----------:|--------------:|:---------------|-----:|
|    0.0923 |        0.0902 | \<0.001        | 1337 |

</div>

As expected, the more defects, the lower the score: about one point
lower for G-2 and three for G-3 than for G-1. G-4 (about −8 points)
rests on only 4 samples. Defect grade alone explains about 9% of the
variation in total score.

## Total score from the cupping attributes

The course version modeled the total from seven of its attributes, first
linearly (OLS0), then with squared terms (OLS1) and with interactions
(OLS2):


    Call:
    lm(formula = f_ols0, data = coffee)

    Residuals:
        Min      1Q  Median      3Q     Max 
    -8.6043 -0.1027  0.1401  0.3533  3.4453 

    Coefficients:
                Estimate Std. Error t value Pr(>|t|)    
    (Intercept)  8.74415    0.87398  10.005  < 2e-16 ***
    aroma        0.99686    0.12607   7.907 5.48e-15 ***
    body         0.42056    0.12079   3.482 0.000514 ***
    acidity      0.76667    0.12880   5.952 3.37e-09 ***
    flavor       2.03267    0.17382  11.694  < 2e-16 ***
    balance      1.65751    0.12216  13.568  < 2e-16 ***
    aftertaste   1.76588    0.15988  11.045  < 2e-16 ***
    sweetness    1.62866    0.04753  34.262  < 2e-16 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 0.9553 on 1330 degrees of freedom
    Multiple R-squared:  0.8742,    Adjusted R-squared:  0.8736 
    F-statistic:  1321 on 7 and 1330 DF,  p-value: < 2.2e-16

### Diagnostics for OLS0

<img src="coffee_quality_files/figure-gfm/fig-ols0-diagnostics-1.png" width="100%" />

- **Residuals vs fitted:** the large residuals are almost all negative,
  down to about −8 points. These are coffees whose totals fall far short
  of what the seven attributes predict. All 25 of the most negative have
  a failed cup on clean cup or uniformity, which the model leaves out.
  The smoothed curve also dips at both ends of the fitted range.
- **Normal Q–Q:** the lower tail is far heavier than a normal
  distribution’s; the upper tail only slightly.
- **Scale–location:** the spread of the residuals is largest for low
  fitted values and smallest around 85 points.
- **Residuals vs leverage:** a few low-scoring samples combine high
  leverage with large residuals, so they pull on the fit.

### Model comparison

<div class="kable-table">

| model               | r.squared | adj.r.squared | sigma |      AIC |      BIC | nobs |
|:--------------------|----------:|--------------:|------:|---------:|---------:|-----:|
| OLS0 linear         |     0.874 |         0.874 | 0.955 | 3684.697 | 3731.487 | 1338 |
| OLS1 + squares      |     0.882 |         0.880 | 0.930 | 3618.389 | 3701.572 | 1338 |
| OLS2 + interactions |     0.844 |         0.842 | 1.067 | 3984.876 | 4052.462 | 1338 |

</div>

In-sample, OLS1 is the best of the three on every measure (adjusted R²,
AIC, BIC and σ), which is why the course version chose it. Adding
interactions (OLS2) makes the fit worse than the plain linear model.

### Out-of-sample error

The course version scored the models on a single 70/30 split without a
random seed, so its number changed on every run. Here the split is
repeated 200 times with a fixed seed:

<div class="kable-table">

| model | mean_mse |  rmse | mse_5th_pct | mse_95th_pct |
|:------|---------:|------:|------------:|-------------:|
| OLS0  |    0.939 | 0.969 |       0.676 |        1.234 |
| OLS1  |    1.038 | 1.019 |       0.690 |        1.536 |
| OLS2  |    1.221 | 1.105 |       0.917 |        1.628 |

</div>

Out of sample, the ranking changes. The plain linear model OLS0 has the
lowest average error (RMSE 0.969 points), and OLS1 comes second (1.019).
The squared terms fit the training data a little better but extrapolate
badly on some held-out samples, so OLS1’s error also varies more from
split to split (see the 95th percentile).

## Why the R-squared is so high

An R² near 0.9 looks like a strong model, but it is mostly arithmetic.
The total *is* the sum of the ten attributes. Regressing it on all ten
recovers that identity: every coefficient is 1 and the residual error is
a rounding error.

<div class="kable-table">

| r.squared |  sigma | nobs |
|----------:|-------:|-----:|
|         1 | 0.0161 | 1338 |

</div>

<div class="kable-table">

| term          | estimate | std.error |
|:--------------|---------:|----------:|
| (Intercept)   |   -0.027 |     0.016 |
| aroma         |    1.001 |     0.002 |
| flavor        |    0.999 |     0.003 |
| aftertaste    |    1.002 |     0.003 |
| acidity       |    0.998 |     0.002 |
| body          |    1.001 |     0.002 |
| balance       |    1.003 |     0.002 |
| uniformity    |    1.003 |     0.001 |
| clean_cup     |    1.000 |     0.001 |
| sweetness     |    0.999 |     0.001 |
| cupper_points |    0.997 |     0.002 |

</div>

OLS0–OLS2 leave out three attributes (uniformity, clean cup and cupper
points), so their residuals are those attributes, and the squared terms
partly stand in for them. A more useful question is which attributes
make totals *differ*. Because the total is a sum, its variance splits
exactly into one share per attribute: Var(total) = Σ Cov(attribute,
total).

<img src="coffee_quality_files/figure-gfm/fig-variance-share-1.png" width="100%" />

<div class="kable-table">

| attribute     | share | perfect_10 |
|:--------------|:------|:-----------|
| clean_cup     | 16.3% | 91%        |
| cupper_points | 12.0% | 0%         |
| aftertaste    | 10.7% | 0%         |
| flavor        | 10.6% | 0%         |
| balance       | 10.0% | 0%         |
| uniformity    | 9.4%  | 86%        |
| acidity       | 8.4%  | 0%         |
| aroma         | 8.1%  | 0%         |
| sweetness     | 7.4%  | 93%        |
| body          | 7.1%  | 0%         |

</div>

Clean cup has the largest share even though 91% of samples score a
perfect 10 on it: when a cup fails, the total drops in two-point steps.
Together, the three cup-by-cup attributes account for 33% of the
variance. This is the finding behind the box plots above: the rare bad
cup is what separates weak coffees from good ones.

## What explains quality beyond the cupping form

The cupping attributes describe the cup; they cannot say *why* one
coffee scores higher than another. For that, the total is modeled on
what is known before tasting: country, altitude class, processing
method, variety, defect count and moisture. The model uses Arabica
samples only. Countries and varieties with fewer than 20 samples are
pooled as “Other”, and a missing processing method or variety becomes
its own level, “Unknown”.

<div class="kable-table">

| model             | r.squared | adj.r.squared | sigma |  df | nobs |
|:------------------|----------:|--------------:|------:|----:|-----:|
| Processing method |     0.019 |         0.016 | 2.665 |   5 | 1308 |
| Altitude class    |     0.055 |         0.052 | 2.615 |   4 | 1308 |
| Defect count      |     0.061 |         0.060 | 2.604 |   1 | 1308 |
| Country           |     0.157 |         0.147 | 2.482 |  16 | 1308 |
| All factors       |     0.237 |         0.215 | 2.380 |  36 | 1308 |

</div>

In-sample R² flatters a model with many dummy variables, so each model
is also scored on held-out data, over 200 random 70/30 splits.
Out-of-sample R² compares the test-set error with that of predicting the
training-set mean for every sample:

<div class="kable-table">

| model             | r2_mean | r2_5th | r2_95th |  rmse | baseline_rmse |
|:------------------|--------:|-------:|--------:|------:|--------------:|
| Processing method |   0.010 | -0.011 |   0.025 | 2.676 |          2.69 |
| Altitude class    |   0.046 |  0.016 |   0.070 | 2.627 |          2.69 |
| Defect count      |   0.058 |  0.020 |   0.088 | 2.611 |          2.69 |
| Country           |   0.131 |  0.086 |   0.177 | 2.507 |          2.69 |
| All factors       |   0.180 |  0.120 |   0.239 | 2.435 |          2.69 |

</div>

<img src="coffee_quality_files/figure-gfm/fig-oos-r2-1.png" width="100%" />

Each factor’s contribution, given all the others (F-tests for dropping
one factor at a time):

<div class="kable-table">

| factor         |  df | sum_of_squares |     F | p.value |
|:---------------|----:|---------------:|------:|:--------|
| country        |  16 |          621.0 |  6.86 | \<0.001 |
| altitude_class |   4 |           82.7 |  3.65 | 0.0058  |
| processing     |   5 |           75.7 |  2.67 | 0.0207  |
| variety        |   9 |          132.0 |  2.60 | 0.0057  |
| log_defects    |   1 |          344.0 | 60.80 | \<0.001 |
| moisture       |   1 |           25.4 |  4.49 | 0.0342  |

</div>

<div class="kable-table">

| term                                | estimate | std.error | p.value |
|:------------------------------------|---------:|----------:|:--------|
| altitude_classSH                    |  0.20200 |    0.2320 | 0.3825  |
| altitude_classHB                    |  0.21200 |    0.2980 | 0.4771  |
| altitude_classSHB                   |  0.75000 |    0.2350 | 0.0015  |
| altitude_classUnknown               | -0.00547 |    0.2540 | 0.9828  |
| processingOther                     | -0.82500 |    0.5230 | 0.1149  |
| processingPulped natural / honey    |  0.67500 |    0.6700 | 0.3135  |
| processingSemi-washed / Semi-pulped |  0.63700 |    0.3710 | 0.0864  |
| processingWashed / Wet              | -0.29700 |    0.2120 | 0.1615  |
| processingUnknown                   |  0.32300 |    0.3280 | 0.3255  |
| log_defects                         | -0.62000 |    0.0795 | \<0.001 |
| moisture                            | -3.34000 |    1.5800 | 0.0342  |

</div>

<img src="coffee_quality_files/figure-gfm/fig-country-effects-1.png" width="100%" />

- **Country** is the strongest factor. Holding the other factors fixed,
  Ethiopian coffees score about 2.7 points above Brazilian ones and
  Kenyan coffees about 1.3 above. Nicaragua (−2.0), Honduras (−1.6) and
  Mexico (−0.9) score lower.
- **Defects** are next: the total falls about 0.6 points each time the
  defect count plus one grows e-fold (roughly triples).
- **Altitude:** only the SHB class stands out, at about 0.7 points above
  low-grown coffee.
- **Processing method and variety** are statistically significant, but
  they matter far less than country (compare the sums of squares above).
- Even with everything combined, about 80% of the variation is left
  unexplained. It reflects what the data do not record (farm practice,
  harvest and storage, the roasting of the sample) and differences
  between cuppers.

# KPIs

These key indicators are computed with `data.table`, using Arabica
samples.

## Aftertaste by processing method

<div class="kable-table">

| processing                |   n | mean_aftertaste |
|:--------------------------|----:|----------------:|
| Unknown                   | 151 |           7.517 |
| Natural / Dry             | 251 |           7.460 |
| Other                     |  26 |           7.333 |
| Pulped natural / honey    |  14 |           7.518 |
| Semi-washed / Semi-pulped |  56 |           7.457 |
| Washed / Wet              | 812 |           7.361 |

</div>

<div class="kable-table">

|                   |   Df |    Sum Sq |   Mean Sq | F value |   Pr(\>F) |
|:------------------|-----:|----------:|----------:|--------:|----------:|
| processing_method |    4 |   2.44324 | 0.6108100 | 5.28473 | 0.0003217 |
| Residuals         | 1154 | 133.37952 | 0.1155802 |      NA |        NA |

</div>

<img src="coffee_quality_files/figure-gfm/fig-kpi-aftertaste-1.png" width="100%" />

The course version concluded that processing does not affect aftertaste.
In fact the differences are statistically significant (see the ANOVA
above), but small: natural coffees average about 0.1 points more than
washed ones. This fits the reputation of naturals for a fuller cup.
Origin may explain part of it, since natural and washed coffees come
from different countries.

## Body by country

<div class="kable-table">

| country_of_origin            |   n | median_body | mean_body | varieties |
|:-----------------------------|----:|------------:|----------:|----------:|
| Japan                        |   1 |       8.080 |      8.08 |         1 |
| Papua New Guinea             |   1 |       8.000 |      8.00 |         0 |
| United States                |   8 |       8.040 |      7.94 |         2 |
| Ethiopia                     |  44 |       7.920 |      7.92 |         6 |
| Ecuador                      |   1 |       7.830 |      7.83 |         0 |
| Peru                         |  10 |       7.920 |      7.80 |         3 |
| Rwanda                       |   1 |       7.750 |      7.75 |         1 |
| Zambia                       |   1 |       7.750 |      7.75 |         1 |
| Kenya                        |  25 |       7.750 |      7.73 |         3 |
| Uganda                       |  26 |       7.670 |      7.69 |         3 |
| United States (Puerto Rico)  |   4 |       7.665 |      7.66 |         1 |
| Indonesia                    |  20 |       7.580 |      7.63 |         8 |
| Vietnam                      |   7 |       7.580 |      7.63 |         3 |
| United States (Hawaii)       |  73 |       7.670 |      7.63 |         3 |
| Colombia                     | 183 |       7.670 |      7.61 |         4 |
| El Salvador                  |  21 |       7.580 |      7.61 |         3 |
| Panama                       |   4 |       7.585 |      7.58 |         3 |
| China                        |  16 |       7.625 |      7.57 |         3 |
| Thailand                     |  32 |       7.580 |      7.55 |         4 |
| Brazil                       | 132 |       7.500 |      7.54 |         6 |
| Costa Rica                   |  51 |       7.500 |      7.54 |         4 |
| Tanzania, United Republic Of |  40 |       7.500 |      7.48 |         4 |
| Guatemala                    | 181 |       7.500 |      7.48 |         6 |
| Taiwan                       |  75 |       7.500 |      7.45 |         6 |
| Nicaragua                    |  26 |       7.420 |      7.40 |         3 |
| Mexico                       | 236 |       7.420 |      7.38 |        10 |
| Honduras                     |  52 |       7.420 |      7.38 |         5 |
| Laos                         |   3 |       7.420 |      7.36 |         2 |
| Malawi                       |  11 |       7.330 |      7.34 |         2 |
| Cote d?Ivoire                |   1 |       7.330 |      7.33 |         0 |
| Philippines                  |   5 |       7.330 |      7.30 |         2 |
| Burundi                      |   2 |       7.290 |      7.29 |         1 |
| Haiti                        |   6 |       7.205 |      7.28 |         2 |
| Myanmar                      |   8 |       7.290 |      7.27 |         2 |
| Mauritius                    |   1 |       7.250 |      7.25 |         0 |
| India                        |   1 |       7.170 |      7.17 |         0 |

</div>

<img src="coffee_quality_files/figure-gfm/fig-kpi-body-1.png" width="100%" />

Among countries with at least ten samples, mean body spans only about
half a point. Among the five largest origins, Colombia has the fullest
body and Mexico the lightest. The extremes of the full table (Japan at
the top, India at the bottom) have a single sample each.

## Flavor and lot size by altitude class

The course version summed the number of bags as a measure of trade
volume. Bags weigh anything from 1 kg to 70 kg, so here the lot size is
the number of bags times the bag weight. A few entries give the weight
of the whole lot instead (for example 320 bags of “19200 kg”, which is
320 × 60 kg), so a bag weight above 100 kg is read as the lot weight. A
weight of 0 counts as missing.

<div class="kable-table">

| altitude_class |   n | mean_flavor | median_lot_kg | total_tonnes |
|:---------------|----:|------------:|--------------:|-------------:|
| Low            | 291 |       7.449 |        300.00 |         1399 |
| SH             | 243 |       7.484 |        380.00 |         1436 |
| HB             | 135 |       7.470 |        300.00 |          685 |
| SHB            | 378 |       7.629 |       9000.00 |         3575 |
| Unknown        | 263 |       7.519 |        635.04 |         1304 |

</div>

<div class="kable-table">

| top_country |   n | median_lot_kg |
|:------------|----:|--------------:|
| Mexico      | 236 |            35 |
| Colombia    | 183 |         17500 |
| Guatemala   | 181 |          9000 |
| Brazil      | 132 |          5520 |
| Taiwan      |  75 |           300 |
| Other       | 503 |           600 |

</div>

SHB coffees have the highest mean flavor, and their median lot is far
larger than in the lower classes. But lot size mostly reflects origin:
most Colombian samples are SHB and come from large commercial lots,
while most Mexican and Taiwanese samples are small. Lot size says little
about altitude itself.

# Conclusions

- **Defects:** Mexico has by far the lowest share of low-defect (G-1)
  samples, at 55%. Every other large origin is at 77% or higher.
- **Consistency:** higher grades have tighter attribute distributions.
  Below-specialty coffees fail on clean cup, uniformity and sweetness.
- **Arabica vs. Robusta:** the large sweetness gap is an artifact of the
  two cupping forms. On the other attributes the species are within 0.3
  points of each other.
- **Origins:** the five largest origins have similar flavor and body
  (about 7.4–7.6). Brazil mostly dries its coffee, and Colombia,
  Guatemala and Mexico mostly wash it.
- **Varieties:** the medians of the ten most common varieties lie within
  a quarter point of each other. Catimor and SL14 lead, but from small
  samples.
- **Altitude:** Arabica totals rise about 0.7 points per doubling of
  altitude. Holding other factors fixed, only the highest class (SHB)
  clearly gains, by about 0.7 points.
- **Processing:** its effects are tiny. Washed coffees are slightly
  sweeter (+0.12), and naturals have slightly more aftertaste (+0.1).
  Processing method explains about 1% of the total score.
- **Cupping attributes:** the course version’s R² of about 0.9 is mostly
  an identity, because the total is the sum of the attributes. In-sample
  criteria favor the model with squared terms (OLS1), but out of sample
  the plain linear model predicts better. Clean cup, uniformity and
  sweetness account for a third of the variance in total score.
- **What explains quality:** origin, altitude, processing, variety,
  defects and moisture together explain about 18% of the variation on
  held-out samples. Country alone explains 13%.

# Limitations and next steps

- **Who submits samples.** CQI grades coffees that producers and traders
  choose to submit, so the data are not a random sample of coffee. A few
  origins dominate them: Mexico, Colombia, Guatemala and Brazil make up
  55%.
- **Missing values.** Altitude is missing or implausible for 20% of
  samples, variety for 17% and processing method for 13%.
- **The cupper.** Scores come from individual cuppers, who are not
  identified. `in_country_partner` (the organization that ran the
  grading) is a rough proxy, but most partners work in a single country,
  so their effect is hard to separate from origin.
- **Robusta.** There are only 28 Robusta samples, graded on a different
  form, so this report says little about Robusta.
- **Next steps:** model cupper or partner effects with a mixed model,
  add the harvest year, and test the findings on CQI data collected
  after 2020.

# Appendix A: Changes from the course version

| Issue in the course version | Consequence | This version |
|----|----|----|
| `theme_set()` ran before any package was loaded | The report knitted only on a machine whose `.Rprofile` loaded the tidyverse | Packages load first |
| The altitude filter also dropped every sample with no altitude | 252 of the 1,339 samples (19%) left every analysis, including 71 of Hawaii’s 73 | Implausible altitudes become missing (class “Unknown”); the samples stay |
| A sample with every score at 0 stayed in | It alone raised OLS0’s R² from 0.884 to 0.937 | Removed |
| R² of about 0.94, read as a strong model | The total is the sum of ten attributes; with all ten, R² is 1 | Reported as an identity; replaced by an exact variance decomposition and a model of origin and processing factors |
| A single train/test split without a random seed | Over 200 splits, OLS1’s test MSE ranged from 0.4 to 23.6, depending on where the zero-score sample fell | Seeded, and averaged over 200 splits |
| OLS1 chosen on in-sample adjusted R², AIC and BIC | Out of sample, the plain linear model OLS0 predicts better | Models compared on 200 held-out splits |
| The conclusion reported an RMSE of 1.25, but the code computed MSE | The headline number was mislabeled | Both are reported |
| Seven “SCAA” grade bands | The SCA protocol defines four classes | SCA classes |
| Robusta’s `sweetness` compared directly with Arabica’s | Robusta’s column is the Bitter/Sweet score of a different form | Flagged; attribute-level analyses use Arabica |
| Text that did not match the output | The altitude chart’s text described colors and dashed lines it did not use; “OLS2: squared and interaction terms” had no squared terms; KPI tables computed sample sizes, variety counts and bag totals but printed one column | Fixed |
| Claims the data did not support | “Processing does not affect aftertaste” (ANOVA p \< 0.001); “SL28 and SL14 are more stable” (their spreads are wider); “bag volume does not depend on altitude” (the bag totals were never shown) | Rewritten to match the output |

The script
[`audit/course_version_audit.R`](audit/course_version_audit.R)
reproduces the course version’s numbers and the measurements in this
table.

# Appendix B: Course reflection (June 2025)

This section is translated from the reflection the course asked for.

## Motivation

Demand for coffee keeps growing. According to Global Information Inc.’s
research report on the global coffee shop market, the market will grow
from USD 96.1 billion in 2024 to USD 184.24 billion in 2033, a compound
annual growth rate of 7.5%. Mordor Intelligence estimates the coffee
market at USD 138.37 billion in 2025, reaching USD 174.25 billion by
2030 (4.72% a year). Both figures point to steady growth in the coffee
industry.

As a student, depending on caffeine is hard to avoid, yet I had never
looked into how coffee quality is graded, how countries and species
differ, or how altitude affects quality. These factors may shape a
coffee’s flavor, aroma and overall quality, and with them what consumers
choose. So I analysed coffee-quality ratings to learn how country,
species and altitude relate to quality. Next time I choose a coffee, I
may not be an expert, but I will know a little more.

## Highlights and disappointments

Making this report was more frustrating than I expected. I was stuck on
the linear regressions for more than a day. I wanted to know whether
sweetness, acidity, aftertaste and the other scores depend on the
processing method. But there are many methods (washed, natural,
semi-washed, honey and more), and origin might matter too. For much of
the project I had plenty of ideas but struggled to carry them out. That
was the most disappointing part, and it is what I most want to improve.

## Programming background

In my first year, the Department of Quantitative Finance required a
Python course. In the fall of my third year I took Statistical Data
Analysis, a course the Institute of Statistics offers to undergraduates.
It used R, but focused on reading output rather than writing code. I
have also taught myself basic SQL.

## R compared with those languages

Honestly, I like R. It feels more intuitive than Python, perhaps because
statisticians designed it: a few simple commands are enough to process
data. I also think R’s charts look much better than Python’s. And I like
being able to try code in the console before deciding whether it belongs
in the main file; RStudio’s interface is a real plus.

## Using this course in the future

I plan to continue in financial engineering or data science, though I
have not decided which. Either way, analysing and interpreting data will
be central. Besides applying what I learned here, I will keep studying
PresTree, the course’s mind-map notes, and look for material online to
build on this foundation and strengthen my technical skills.

## Functions used and how often

The counts below are computed from this report’s own code, so they stay
accurate when the code changes.

<img src="coffee_quality_files/figure-gfm/function-usage-1.png" width="100%" />

Q: Which functions, or combinations of functions, were most useful?<br>
A: `group_by()` with `summarise()` or `mutate()`, and `facet_wrap()`
with `reorder_within()` and `scale_x_reordered()`.

## Effort by section

<img src="coffee_quality_files/figure-gfm/fig-effort-1.png" width="100%" />

# Acknowledgements

Special thanks to my instructor, Chair Professor Ching-Fan Chung. In
class he used the example of thanking the driver when getting off a bus
to say that he needs no thanks, but I hope he will accept mine anyway,
for three things:

1.  His explanations of R were detailed and practical, and the homework
    never went beyond what he taught. Anyone who listened in class could
    finish it without too much effort, and it doubled as review.
2.  He kept updating the course materials, always adding more, so the
    whole semester felt rich.
3.  PresTree is a tool I marvelled at every time I used it. I often
    spent an hour or more reading through it, amazed at the work behind
    such a well-structured mind map. Thank you for the care and
    generosity in sharing it.

# References

- TidyTuesday, coffee ratings (7 July 2020):
  <https://github.com/rfordatascience/tidytuesday/tree/main/data/2020/2020-07-07>
- James LeDoux, Coffee Quality Institute database scrape:
  <https://github.com/jldbc/coffee-quality-database>
- Specialty Coffee Association, cupping protocols (total-score classes
  and the per-cup scoring of uniformity, clean cup and sweetness).
- Global Information Inc., *Global Coffee Shops Market Research Report:
  Industry Analysis, Size, Share, Growth, Trends and Forecast 2025 to
  2033* (in Chinese):
  <https://www.gii.tw/report/vmr1683596-global-coffee-shops-market-research-report.html>
- Mordor Intelligence, *Coffee Market: Industry Analysis, Size &
  Forecast (2025–2030)*:
  <https://www.mordorintelligence.com/industry-reports/coffee-market>
- Insinger Kaffee, “A complete guide to coffee-bean grades: grading
  standards and quality indicators by origin” (in Chinese):
  <https://www.insingerkaffee.com.tw/Article/Detail/14737>
- GQ Taiwan, “Is pour-over always good coffee? How natural and washed
  differ: five things to know about pour-over” (in Chinese):
  <https://www.gq.com.tw/life/article/手沖咖啡-好咖啡>
