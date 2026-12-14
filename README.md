# Hormone Use and Cancer Risk: A Computational Analysis of NHANES 1999-2016

BIO 362 Final Project - Relle Cook and Samantha John\
December 13th, 2026


## Background

Hormonal events such as pregnancy, menstruation, and menopause, as well as their associated symptoms, dictate many women's lives. The hormonal changes that are a part of these events can affect quality of life, both short- and long-term. Treatments, such as birth control, estrogen, and hormone therapy, can help manage symptoms, menstrual and menopausal, for many women. 

The literature surrounding the effect of hormone treatment and therapies on cancer diagnoses rates is limited. Some report increased cancer prevalence, while others report no difference or even reduced cancer diagnosis in women that have consistently used birth control. Many unanswered questions and misconceptions about the long-term effects of these treatments and their patterns of use discourage women from seeking the help that they need to manage hormonal symptoms.

Through computational and statistical data analysis, we hope to be able to detect any true association between hormonal event treatment and breast, ovarian, and uterine cancer prevalence.

## Hypothesis 

Among NHANES participants in the years 1999-2016, the prevalence of reported ovarian, uterine, and breast cancer diagnoses differs between those that have used hormonal contraceptive, estrogen, or menopausal hormone therapy and those who have not.

## Data

The National Health and Nutrition Examination Survey (NHANES), conducted by the Centers for Disease Control and Prevention (CDC), collects information on health and health-related experiences across the United States. We used NHANES data on cancer diagnoses, including age at diagnosis for breast, ovarian, and uterine cancers, as well as reproductive health data on birth control, estrogen, and hormone therapy use.

The data was acquired through the `nhanesA` R package.

We chose the years 1999-2016 because it was the longest contiguous stretch of cycles that asked questions we felt were relevant but still comparable between one another. We ended up using questions from the Medical Conditions Questionnaire (for cancer data), Reproductive Health Questionnaire (for hormone treatment usage), and the demographics (DEMO, for age and survey weights) information for each of these cycles. 

Only participant ID (SEQN) and relevant cancer status and horomone usage questions were kept in each of the data sets. The columns were then binarized by usage status, joined by participant ID and cycle, and filtered to drop individuals with missing (NA) cancer and hormone usage information. 

The demographic information that we needed, age and survey weighting, was added to the complete joined cancer/hormone usage data (no dropped NA values) in order to run regressions in the later parts of our analysis.

## Methods Summary

Initially, we performed a categorical association analysis to determine if there was an association between any of the hormone events and hormone related cancers. We calculated expected counts for each of the categories, determined that many were less than 5, and accordingly chose to do a Fisher's exact test rather than a chi-squared test.

In the same file, we did a pooled analysis by stratifying the data by cycle and performing a Cochran-Mantel-Haenszel test, which is a categorical test that controls for a confounding variable, i.e. the survey cycle.

After doing some further research into NHANES, how the data is collected, and how it is reported, we noticed that we were not accounting for the survey weights, a correction that is applied to the data to make it more representative. So, we decided that using the `survey` package to redo the pooled analysis would be an appropriate approach to take into account both survey weighting and survey cycle. According to CDC NHANES Weighting Tutorial, NHANES data is collected in two phases: a home interview and a medical exam. All questions in our data were asked during the examination and so we chose to use MEC survey weights in the following pooled analyses, in addition to adjusting p-values using the Holm method.

We concluded our project by performing two regressions on birth control and hormone therapy groups. One of which was a logistic regression with age and cancer diagnosis to determine if the results are real or just due to cancer prevalence increasing with age. The logistic model was designed in such a way to adjust for both cycle and age. The other of which was a linear regression on age at diagnosis to see if the difference, if not only attributed to age, could be detected there as well.

## Results

### 1. Unadjusted associations

**Per cycle (Fisher's exact test):** Of the 81 cycle-level tests, 13 had p values less than 0.05, which is 9 more than what we would expect by chance. After multiple-testing correction, 4 tests (cycles) remained significant, all of which were hormone therapy.

**Pooled across cycles (Cochran-Mantel-Haenszel, stratified by cycle):** Hormone therapy was significantly associated with all three cancer types of interest, while estrogen and birth control use showed no significant association.

| Treatment | Cancer | Odds ratio (95% CI) | Holm-adjusted p |
|---|---|---|---|
| Hormone therapy | Ovarian | 2.86 (1.91–4.25) | 1.6 × 10⁻⁶ |
| Hormone therapy | Breast | 2.01 (1.69–2.39) | 1.3 × 10⁻¹³ |
| Hormone therapy | Uterine | 2.02 (1.47–2.74) | 5.9 × 10⁻⁵ |

### 2. Survey-weighted associations

After accounting for NHANES survey weights and adjusting for cycle, we obtained the same results for all three cancer types: an association exists among hormone therapy groups.

| Treatment | Cancer | Odds ratio (95% CI) | p | Holm-adjusted p |
|---|---|---|---|---|
| Hormone therapy | Ovarian | 2.66 (1.65–4.29) | 8.6 × 10⁻⁵ | 6.0 × 10⁻⁴ |
| Hormone therapy | Breast | 1.88 (1.53–2.30) | 1.2 × 10⁻⁸ | 1.1 × 10⁻⁷ |
| Hormone therapy | Uterine | 2.57 (1.81–3.65) | 4.4 × 10⁻⁷ | 3.5 × 10⁻⁶ |
| Birth control | Ovarian | 0.64 (0.42–0.999) | 0.049 | 0.25 |
| Birth control | Breast | 0.76 (0.62–0.94) | 0.011 | 0.065 |

Birth control had a significant p-value and odds ratios below 1 for breast and ovarian cancer, but neither survived Holm correction. Estrogen showed no association, which will be addressed in the limitations section below.

### 3. Age-adjusted associations

Adding participant age to the survey-weighted models changed our results in a substantial way:

| Treatment | Cancer | Odds ratio (95% CI) | p | Holm-adjusted p |
|---|---|---|---|---|
| Hormone therapy | Ovarian | 1.94 (1.11–3.37) | 0.020 | 0.16 |
| Hormone therapy | Uterine | 1.57 (1.06–2.31) | 0.024 | 0.17 |
| Birth control | Breast | **1.51 (1.19–1.90)** | **0.0007** | **0.0067** |

**Hormone therapy:** Much, but not all, of the association was explained by age. Hormone therapy is used mostly by older women, and, as we know, cancer risk rises with age. The breast cancer association disappeared entirely, while the ovarian and uterine associations weakened but remained significant before Holm multiple correction adjustment.

**Birth control:** Interestingly, the breast cancer association reversed direction once age was included. Without considering age, birth control appeared protective (OR 0.76). With age, birth control use was associated with higher odds of breast cancer (OR 1.51). This is consistent with age being a confounding variable: women who report using birth control tend to be younger and are less likely to have had breast cancer. This was the only age-adjusted result that remained significant after correction for multiple testing.

![Hormone therapy and cancer status, age-adjusted odds ratios](FinalProject/hormone_plots/forest_plot_ht.png)
![Birth control and cancer status, age-adjusted odds ratios](FinalProject/plots/forest_plot_bc.png)

### 4. Age at diagnosis

Among participants diagnosed with each kind of cancer, neither treatment was significantly associated (at the 0.05 level) with age at diagnosis after adjusting for current age and cycle:

| Treatment | Cancer | Difference in age at diagnosis, years (95% CI) | p |
|---|---|---|---|
| Birth control | Breast | +0.2 (−1.6 to 2.0) | 0.84 |
| Birth control | Ovarian | +5.3 (−3.0 to 13.7) | 0.17 |
| Birth control | Uterine | +1.6 (−3.6 to 6.8) | 0.53 |
| Hormone therapy | Breast | +1.7 (−0.2 to 3.5) | 0.075 |
| Hormone therapy | Ovarian | −3.0 (−9.4 to 3.4) | 0.30 |
| Hormone therapy | Uterine | −2.9 (−7.4 to 1.7) | 0.21 |

### Summary

- Hormone therapy was strongly associated with all three cancers in unadjusted and survey-weighted analyses. After adjusting for age, no cancer types showed significant association, which is to be expected in situations where age is a large confounding factor.
- The only age-adjusted results that remained significant after correction was birth control use and breast cancer. It was associated with a lower odds of cancer before age adjustment, but higher odds after.
- Estrogen showed no association with any cancer, possibly due to the small number of data points limiting our ability to detect a real effect.
- Neither treatment was significantly associated with age at diagnosis. 

## Limitations

We ran into many limitations throughout the process of this project, both initially finding and working with our data, and as we tried to understand more of what we were seeing in the data we were able to obtain. Some of the main limitations of a project of this nature include:

- It took us a considerable amount of time to find data on reproductive health AND cancer for women. There is not a lot of data on reproductive health and hormone related conditions, making it incredibly difficult to perform analyses like the one we attempted here. And, as we see, when there is data, it is not the best quality (like survey data).
- Since our data is cross-sectional and self-reported, there is much bias and error introduced that can't be accounted for in a meaningful way.
- There were very few cancer cases that had data for age at diagnosis, making it difficult to run meaningful regressions. 
- Very few people answered (or were asked) the question about using estrogen, meaning that if there is a real effect, it is almost certain that we wouldn't be able to detect it. 
- Survey questions are worded differently or entirely dropped between cycles, making it difficult to explore topics we were interested in doing further exploration into (for example, the question asking when a participant started taking birth control was omitted).
- We had no record of family history or genetic risk factors, such as presence of BRCA mutations in those that were diagnosed with breast cancer. 
- There are many other confounding factors (such as access to healthcare, other hormone events like pregnancies), that we were unable to look into due to lack of time (and data). We picked age because it seemed the most relevant in regards to getting hormone therapy (which is used mostly by older women) as a significant result.
- Contraceptive formulas, hormone therapy, general healthcare quality has changed drastically between 1999 and 2016, introducing a confounding factor in our pooled analyses. 
- Analyses performed can only comment on association, rather than causation, which is the ideal question to be answered. 

## Repository Structure 

```
FinalProject/
├── run.R                         # runs the whole pipeline
├── *.ipynb                       # analysis notebooks (see Workflow)
├── birth_control_data/
├── birth_control_and_age_data/
├── cancer_data/
├── cancer_age_data/
├── estrogen_data/
├── hormone_therapy_data/
├── hormone_vs_cancer_data/       # joined hormone + cancer tables (join_bc, join_e, join_ht)
├── joined_age_data/
├── joined_age_data_with_weights/
├── plots/                        # output figures - birth control
└── hormone_plots/               # output figures - hormone therapy 
```

## Workflow

1. `birth_control_and_hormone_data_collection`: search and explore NHANES for applicable hormone treatment questions, binarize and clean data
2. `cancer_data` / `cancer_age_data`: get cancer diagnosis status and age at diagnosis from NHANES medical questionnaire
3. `join_data`: join hormone and cancer data for each cycle, create directory and write csv files
4. `association_analysis`: Fisher's exact test per cycle, followed by a Cochran-Mantel-Haenszel test stratified by cycle with multiple testing correction
5. `weighted_association_analysis`: survey-weighted `svyglm` adjusted for cycle and started to investigate age
6. `join_age_data` / `add_weights_to_age_data`: build the full pooled dataset including age and survey weight information from the DEMO info from NHANES
7. `explanatory_analysis_birth_control` / `explanatory_analysis_hormone`: perform an age-adjusted logistic regression and linear regression on age at diagnosis

## Reproduction 

Requirements:
- `R`
- `Jupyter` (on PATH) with `nbconvert`
- `IRkernel`
- `nhanesA`
- `tidyverse`
- `survey`

Run from the repo root or `FinalProject/` with `Rscript run.R`.

The script `run.R` has been provided to easily reproduce our results. The script will install any missing R packages, check for `Jupyter` availability, ensure that it is being run from the correct directory, and then run all necessary notebooks, providing progress messages as it completes tasks, and printing `sessionInfo()` at the conclusion of a run.

In a full run, NHANES data is downloaded from the internet. Be sure that you have a stable internet connection if trying to reproduce results.

Note that notebooks are executed **in place**. Any subsequent runs of notebooks that create files will overwrite the preexisting save files.

Dependent on internet connection strength, a full run takes approximately 10 minutes, most of which is downloading data from NHANES.

## Acknowledgements

## References

### Data and methods
1. Centers for Disease Control and Prevention, National Center for Health Statistics. *National Health and Nutrition Examination Survey (NHANES), 1999–2016.* https://www.cdc.gov/nchs/nhanes/
2. Centers for Disease Control and Prevention, National Center for Health Statistics. *NHANES Tutorials: Weighting Module.* https://wwwn.cdc.gov/nchs/nhanes/tutorials/weighting.aspx (accessed December 2026)

### Software
3. Ale, L., Gentleman, R., Sonmez, T. F., Sarkar, D., & Endres, C. (2024). nhanesA: achieving transparency and reproducibility in NHANES research. *Database*, 2024, baae028.
4. Lumley, T. (2004). Analysis of complex survey samples. *Journal of Statistical Software*, 9(1), 1–19. (`survey` R package)