getwd()

data_path <- "C:/Users/Андрей/Downloads/DataSet_No_Details.csv"
df <- read.csv(data_path)

install.packages(c("skimr", "dplyr", "visdat", "naniar", "mice", "ggplot2", "tidyr"))

library(skimr)
library(dplyr)
library(visdat)
library(naniar)
library(mice)
library(ggplot2)
library(tidyr)

dir.create("outputs", showWarnings = FALSE)

str(df)
skim(df)

cols_to_remove <- c(
  "h_index_34", "h_index_56", "hormone10_1", "hormone10_2",
  "an_index_23", "outcome", "factor_eth", "factor_h",
  "factor_pcos", "factor_prl"
)

MD_df <- df %>% select(-any_of(cols_to_remove))

factor_df <- df %>%
  select(record_id, outcome, factor_eth, factor_h, factor_pcos, factor_prl)

str(MD_df)
summary(factor_df)

sum(is.na(MD_df))
colSums(is.na(MD_df))
skim(MD_df)

na_stats <- colMeans(is.na(MD_df)) * 100

na_stats_filtered <- na_stats[na_stats <= 35]
na_table_under_35 <- data.frame(
  Column = names(na_stats_filtered),
  NA_Percent = as.numeric(na_stats_filtered),
  row.names = NULL
)

na_stats_filtered_1 <- na_stats[na_stats > 35]
na_table_over_35 <- data.frame(
  Column = names(na_stats_filtered_1),
  NA_Percent = as.numeric(na_stats_filtered_1),
  row.names = NULL
)

write.csv(na_table_under_35, "outputs/na_stats_under_35.csv", row.names = FALSE)
write.csv(na_table_over_35, "outputs/na_stats_over_35.csv", row.names = FALSE)
write.csv(factor_df, "outputs/factor_data.csv", row.names = FALSE)

png("outputs/missing_data_pattern.png", width = 1400, height = 900, res = 150)
vis_miss(MD_df)
dev.off()

png("outputs/missing_data_by_variable.png", width = 1400, height = 900, res = 150)
gg_miss_var(MD_df)
dev.off()

cols_to_remove1 <- c("hormone9", "hormone11", "hormone12", "hormone13", "hormone14")
handle_MD_df <- MD_df %>% select(-any_of(cols_to_remove1))

str(handle_MD_df)
skim(handle_MD_df)

write.csv(handle_MD_df, "outputs/handle_MD_df.csv", row.names = FALSE)

handle_MD_df_mcar <- handle_MD_df %>%
  mutate(across(where(is.character), as.factor)) %>%
  mutate(across(where(is.factor), as.numeric))

mcar_result <- mcar_test(handle_MD_df_mcar)
print(mcar_result)

write.csv(as.data.frame(mcar_result), "outputs/mcar_test_result.csv", row.names = FALSE)

if (mcar_result$p.value > 0.05) {
  mcar_conclusion <- "p-value > 0.05 -> fail to reject H0. Data is likely MCAR."
} else {
  mcar_conclusion <- "p-value <= 0.05 -> reject H0. Data is likely NOT MCAR."
}

cat(mcar_conclusion, "\n")
writeLines(mcar_conclusion, "outputs/mcar_conclusion.txt")

imputation_data <- handle_MD_df[, !names(handle_MD_df) %in% "New"]

set.seed(123)

imputed_handle_MD_df_pmm <- mice(
  imputation_data,
  m = 5,
  method = "pmm",
  maxit = 5,
  seed = 123,
  printFlag = FALSE
)

print(imputed_handle_MD_df_pmm)

png("outputs/pmm_convergence_plot.png", width = 1400, height = 900, res = 150)
plot(imputed_handle_MD_df_pmm)
dev.off()

imputed_handle_MD_df_final_pmm <- complete(imputed_handle_MD_df_pmm, 1)

str(imputed_handle_MD_df_final_pmm)

remaining_na_pmm <- sum(is.na(imputed_handle_MD_df_final_pmm))
print(remaining_na_pmm)

write.csv(imputed_handle_MD_df_final_pmm, "outputs/imputed_handle_MD_df_final_pmm.csv", row.names = FALSE)
writeLines(
  paste("Remaining missing values after PMM imputation:", remaining_na_pmm),
  "outputs/pmm_remaining_na.txt"
)

p_pmm <- ggplot() +
  geom_density(
    data = handle_MD_df,
    aes(x = hormone10_generated, fill = "Original"),
    alpha = 0.5,
    na.rm = TRUE
  ) +
  geom_density(
    data = imputed_handle_MD_df_final_pmm,
    aes(x = hormone10_generated, fill = "Imputed PMM"),
    alpha = 0.5,
    na.rm = TRUE
  ) +
  labs(
    title = "Density Plot of hormone10_generated: Original vs Imputed (PMM)",
    x = "hormone10_generated",
    y = "Density",
    fill = "Dataset"
  ) +
  scale_x_continuous(limits = c(0, 2))

ggsave("outputs/density_plot_pmm.png", plot = p_pmm, width = 10, height = 6, dpi = 300)

set.seed(123)

imputed_handle_MD_df_rf <- mice(
  imputation_data,
  m = 5,
  method = "rf",
  maxit = 5,
  seed = 123,
  printFlag = FALSE
)

print(imputed_handle_MD_df_rf)

png("outputs/rf_convergence_plot.png", width = 1400, height = 900, res = 150)
plot(imputed_handle_MD_df_rf)
dev.off()

imputed_handle_MD_df_final_rf <- complete(imputed_handle_MD_df_rf, 1)

remaining_na_rf <- sum(is.na(imputed_handle_MD_df_final_rf))
print(remaining_na_rf)

write.csv(imputed_handle_MD_df_final_rf, "outputs/imputed_handle_MD_df_final_rf.csv", row.names = FALSE)
writeLines(
  paste("Remaining missing values after RF imputation:", remaining_na_rf),
  "outputs/rf_remaining_na.txt"
)

p_rf <- ggplot() +
  geom_density(
    data = handle_MD_df,
    aes(x = hormone10_generated, fill = "Original"),
    alpha = 0.5,
    na.rm = TRUE
  ) +
  geom_density(
    data = imputed_handle_MD_df_final_rf,
    aes(x = hormone10_generated, fill = "Imputed RF"),
    alpha = 0.5,
    na.rm = TRUE
  ) +
  labs(
    title = "Density Plot of hormone10_generated: Original vs Imputed (RF)",
    x = "hormone10_generated",
    y = "Density",
    fill = "Dataset"
  ) +
  scale_x_continuous(limits = c(0, 2))

ggsave("outputs/density_plot_rf.png", plot = p_rf, width = 10, height = 6, dpi = 300)

outliers_data <- imputed_handle_MD_df_final_pmm %>%
  select(lipids1, lipids2, lipids3, lipids4, lipids5) %>%
  pivot_longer(everything(), names_to = "variable", values_to = "value")

p_outliers <- ggplot(outliers_data, aes(x = variable, y = value)) +
  geom_boxplot(fill = "lightblue", alpha = 0.7) +
  labs(
    title = "Outlier Detection",
    x = "Variables",
    y = "Value"
  ) +
  theme_minimal()

ggsave("outputs/outlier_detection_selected.png", plot = p_outliers, width = 10, height = 6, dpi = 300)

p_all_boxplots <- imputed_handle_MD_df_final_pmm %>%
  select(where(is.numeric)) %>%
  pivot_longer(everything()) %>%
  ggplot(aes(y = value)) +
  geom_boxplot() +
  facet_wrap(~name, scales = "free") +
  labs(title = "Boxplots for Outlier Detection")

ggsave("outputs/outlier_detection_all_numeric.png", plot = p_all_boxplots, width = 14, height = 10, dpi = 300)

lipids5_na <- sum(is.na(handle_MD_df$lipids5))
print(lipids5_na)

writeLines(
  paste("Missing values in lipids5 before imputation:", lipids5_na),
  "outputs/lipids5_missing_before_imputation.txt"
)

comparison_text <- c(
  paste("Little's MCAR test p-value:", mcar_result$p.value),
  mcar_conclusion,
  paste("Remaining missing values after PMM:", remaining_na_pmm),
  paste("Remaining missing values after RF:", remaining_na_rf),
  "PMM and RF were both applied for comparison.",
  "PMM preserves the distribution of continuous variables well.",
  "RF can be useful when nonlinear relationships are expected."
)

writeLines(comparison_text, "outputs/final_conclusion.txt")

