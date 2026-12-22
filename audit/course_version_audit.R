# Audit of the course version (spring 2025)
#
# Re-runs the course version's pipeline exactly as submitted, prints the
# numbers it reported, and measures each problem listed in Appendix A of the
# report and in the README.
#
# Run from the repository root:
#   Rscript audit/course_version_audit.R

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(tidyr)
  library(broom)
})

raw <- read_csv("data/coffee_ratings.csv", show_col_types = FALSE)

say <- function(...) cat(sprintf(...), "\n", sep = "")
header <- function(x) cat("\n==", x, "==\n")

# ---- The course version's pipeline, as submitted -----------------------------
# The altitude filter keeps rows where both conditions are TRUE, so it also
# drops every row with a missing altitude.
course <- raw |>
  mutate(defects_total = category_one_defects + category_two_defects + quakers) |>
  filter(altitude_high_meters < 2500, altitude_mean_meters < 2500) |>
  mutate(altitude_category = case_when(
    altitude_mean_meters >= 1500 ~ "SHB",
    altitude_mean_meters >= 1350 ~ "HB",
    altitude_mean_meters >= 1200 ~ "SH",
    TRUE                         ~ "low altitude"))

top5 <- course |>
  filter(!is.na(country_of_origin)) |>
  count(country_of_origin) |>
  arrange(desc(n)) |>
  slice(1:5) |>
  pull(country_of_origin)

course <- course |>
  mutate(top_country = ifelse(country_of_origin %in% top5, country_of_origin, "Other"),
         defect_grade = case_when(
           defects_total <= 5  ~ "G-1",
           defects_total <= 15 ~ "G-2",
           defects_total <= 50 ~ "G-3",
           defects_total <= 80 ~ "G-4",
           defects_total > 80  ~ "G-5",
           TRUE                ~ "Unclassified"))

# ---- 1. Rows silently dropped by the altitude filter -------------------------
header("1. Altitude filter")
hawaii <- "United States (Hawaii)"
say("Rows kept: %d of %d (%d dropped, %.1f%%)", nrow(course), nrow(raw),
    nrow(raw) - nrow(course), 100 * (1 - nrow(course) / nrow(raw)))
say("  of which missing altitude: %d", sum(is.na(raw$altitude_mean_meters)))
say("Hawaii samples kept: %d of %d", sum(course$country_of_origin == hawaii, na.rm = TRUE),
    sum(raw$country_of_origin == hawaii, na.rm = TRUE))
say("Zero-score sample still in the data: %s", any(course$total_cup_points == 0))

# ---- 2. The attribute models: as submitted, and without the zero-score sample -
header("2. Attribute models (R-squared)")
f_ols0 <- total_cup_points ~ aroma + body + acidity + flavor + balance + aftertaste + sweetness
f_ols1 <- update(f_ols0, . ~ . + I(aroma^2) + I(body^2) + I(acidity^2) + I(flavor^2) +
                   I(balance^2) + I(aftertaste^2) + I(sweetness^2))
f_ols2 <- total_cup_points ~ (aroma + flavor + sweetness) * (body + acidity)
f_all10 <- total_cup_points ~ aroma + flavor + aftertaste + acidity + body + balance +
  uniformity + clean_cup + sweetness + cupper_points

fits <- function(data) {
  bind_rows(lapply(list(OLS0 = f_ols0, OLS1 = f_ols1, OLS2 = f_ols2, all_ten = f_all10),
                   function(f) glance(lm(f, data = data))), .id = "model") |>
    select(model, r.squared, adj.r.squared, sigma, AIC, BIC, nobs)
}
no_zero <- filter(course, total_cup_points > 0)
print(bind_rows(`as submitted` = fits(course), `without zero-score sample` = fits(no_zero),
                .id = "data") |>
        mutate(across(where(is.double), ~ round(.x, 3))), n = Inf, width = Inf)

# ---- 3. Test-set error without a seed ----------------------------------------
# The course version ran one 70/30 split with no seed. Repeat that split 200
# times (this audit's own seed) to see how much the reported number could vary.
header("3. Test MSE over 200 random 70/30 splits (course sample)")
set.seed(1)
zero_row <- which(course$total_cup_points == 0)
splits <- replicate(200, {
  i <- sample(nrow(course), 0.7 * nrow(course))
  test <- course[-i, ]
  c(ols0 = mean((predict(lm(f_ols0, course[i, ]), test) - test$total_cup_points)^2),
    ols1 = mean((predict(lm(f_ols1, course[i, ]), test) - test$total_cup_points)^2),
    zero_in_test = !(zero_row %in% i))
})
splits <- as_tibble(t(splits))
say("OLS1 test MSE: min %.2f, median %.2f, max %.2f", min(splits$ols1),
    median(splits$ols1), max(splits$ols1))
say("  median when the zero-score sample is in the test set: %.2f; when it is not: %.2f",
    median(splits$ols1[splits$zero_in_test == 1]), median(splits$ols1[splits$zero_in_test == 0]))
say("Mean test MSE, OLS0 vs OLS1: %.3f vs %.3f", mean(splits$ols0), mean(splits$ols1))
say("Median test MSE, OLS0 vs OLS1: %.3f vs %.3f", median(splits$ols0), median(splits$ols1))
say("Share of splits where OLS0 beats OLS1: %.0f%%", 100 * mean(splits$ols0 < splits$ols1))

# ---- 4. Claims in the text ---------------------------------------------------
header("4. Claims in the course version's text")
say("Aftertaste ~ processing method, ANOVA p-value: %.5f",
    anova(lm(aftertaste ~ processing_method, data = course))$`Pr(>F)`[1])

variety_iqr <- course |>
  filter(variety %in% c("SL28", "SL14", "Bourbon", "Caturra")) |>
  group_by(variety) |>
  summarise(n = n(), median_flavor = median(flavor), iqr_flavor = IQR(flavor))
print(variety_iqr |> mutate(across(where(is.double), ~ round(.x, 3))))

g1 <- course |>
  filter(defect_grade != "Unclassified") |>
  count(top_country, defect_grade) |>
  group_by(top_country) |>
  mutate(share = n / sum(n)) |>
  filter(defect_grade == "G-1")
say("G-1 share by origin: %s", paste(sprintf("%s %.1f%%", g1$top_country, 100 * g1$share), collapse = ", "))

pm <- filter(course, processing_method != "Other", !is.na(processing_method))
sweet <- lm(sweetness ~ processing_method, data = pm)
washed <- tidy(sweet) |> filter(term == "processing_methodWashed / Wet")
say("Sweetness, washed vs natural: %+.3f (p = %.3f); overall F-test p = %.3f; R-squared = %.4f",
    washed$estimate, washed$p.value, glance(sweet)$p.value, glance(sweet)$r.squared)

say("Arabica vs Robusta mean sweetness: %.2f vs %.2f",
    mean(course$sweetness[course$species == "Arabica"]),
    mean(course$sweetness[course$species == "Robusta"]))
