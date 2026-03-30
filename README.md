Module: Data Manipulation and Cleaning

Assignment
This module contains the analysis of missing data in the dataset `DataSet_No_Details.csv`, including data preparation, missing value diagnostics, Little’s MCAR test, and multiple imputation using the MICE package in R.

Data description
The dataset contains 1148 observations and biomedical variables, including hormone indicators, lipid profile variables, carbohydrate metabolism, lipid peroxidation markers, antioxidant indicators, and several factor variables.

Files included

1. README.txt
Description of the assignment, dataset, R version, procedures, and folder contents.

2. DataSet_No_Details.csv
Source dataset used for analysis.

3. code_analysis.R
R script used for data preparation, missing data analysis, Little’s MCAR test, imputation, and visualization.

4. outputs/
This folder contains the output files generated during the analysis:
- na_stats_under_35.csv
- na_stats_over_35.csv
- factor_data.csv
- handle_MD_df.csv
- mcar_test_result.csv
- mcar_conclusion.txt
- imputed_handle_MD_df_final_pmm.csv
- imputed_handle_MD_df_final_rf.csv
- pmm_remaining_na.txt
- rf_remaining_na.txt
- lipids5_missing_before_imputation.txt
- final_conclusion.txt
- missing_data_pattern.png
- missing_data_by_variable.png
- pmm_convergence_plot.png
- rf_convergence_plot.png
- density_plot_pmm.png
- density_plot_rf.png
- outlier_detection_selected.png
- outlier_detection_all_numeric.png

R version
The analysis was performed in R 4.0+.

Packages used
- skimr
- dplyr
- visdat
- naniar
- mice
- ggplot2
- tidyr

Procedures used
1. Import of the source dataset.
2. Inspection of the data structure and summary statistics.
3. Removal of selected variables not used in the missing data analysis.
4. Calculation of missing value percentages.
5. Visualization of missing data patterns.
6. Removal of variables with more than 35% missing values.
7. Little’s MCAR test for the dataset `handle_MD_df`.
8. Multiple imputation using MICE with the default `pmm` method.
9. Multiple imputation using MICE with the `rf` method for comparison.
10. Comparison of original and imputed distributions using density plots.
11. Outlier detection using boxplots.

Main results
- Little’s MCAR test showed that the missing data were not MCAR (p-value <= 0.05).
- Multiple imputation was performed using both PMM and RF methods.
- Most variables were imputed successfully.
- Some missing values remained because the variable `lipids5` was detected as collinear and was not imputed.

Conclusion
The missing data mechanism in the dataset `handle_MD_df` is not MCAR. Multiple imputation using PMM and RF was applied to handle missing values. PMM was considered appropriate for continuous variables because it preserves the original distribution of the data. The generated graphs and output files are stored in the `outputs` folder.
