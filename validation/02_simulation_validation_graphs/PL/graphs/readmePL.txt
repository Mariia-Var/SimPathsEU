SimPaths PL - validation graphs: simulation configuration
=========================================================

The graphs in this folder were produced from the simulation run of 27 Nov 2026.

  Set-up                  alignment_00_populationOFF
  Aligned processes       none
  Simulated data          simulated_data/alignment_00_populationOFF/csv
  Output written          2026-11-27 13:09:19 (SimPaths README.md)
  This file written       29 Nov 2026 13:37:58 by 05_write_graphs_readme.do


RUN SET-UP
  Country                 PL
  Number of runs          5 (run = 1 to 5 in the CSV files)
  Population size         50,000
  Start year              2011
  End year                2023 (inclusive)
  Random seeds            1821 to 1825 (run k uses 1821 + k - 1)
  Bootstrap               ON - regression coefficients are re-drawn in each run
  Base price year         2015 (financial variables in real 2015 prices)
  Training data           no
  Output check            5 runs, years 2011-2023 in AlignmentStatistics.csv


ALIGNMENT
  Population              off
  Fertility               off
  Cohabitation            off
  In school               off
  Employment              off
  Retirement              off
  Disability              off
  Education               off

OTHER MODEL OPTIONS
  Intertemporal optimisations     off
  Project mortality               on


VALIDATION SETTINGS (00_master_simulation_validation_PL.do)
  Years plotted           2011-2023 (min_sim_year / max_sim_year)
  Age band                18-65 (min_age / max_age, poverty graphs)
  Outlier trimming        on - values below p1 / above p99 dropped in the
                          income, wage, poverty and inequality graphs
                          (trim_outliers)
  Validation data         EU-SILC, initpop_data/PL_pooled_ipop.dta
  Runs in the graphs      time series: mean over runs, band = mean +/- 1.96 SD
                          across runs; yearly income distributions (_dist_YYYY)
                          and self-rated health histograms: run 1 only
  Settings source         defaults in 05_write_graphs_readme.do (not run from
                          00_master) for: min_sim_year max_sim_year min_age
                          max_age trim_outliers


GRAPH FOLDERS
  SimPaths output is compared with EU-SILC, except alignment_targets/.

  File names: validation_PL_<topic>_...; _ts_ = time series;
  _dist / _hist / _cat_YYYY = one graph per year; _both / _male / _female /
  _gender = sex split; numbers such as 16_65 = age range; _bu = benefit-unit
  level, _ind = individual level; _hrs_work = by weekly hours band.
  [n graphs] = number of graph files in the folder.

  economic_activity/     Activity status shares (employed, student, not
                         employed, retired) by age group, sex and partnership
                         status; joint employment status of couples; employment
                         and students by age group; retirement 50+ by
                         partnership [48 graphs]
  education/             Education level shares (incl. 3 categories) by age
                         group and sex; leaving education [18 graphs]
  hours_worked/          Weekly hours: time series, yearly histograms and
                         hours-category shares, by sex [98 graphs]
  wages/                 Hourly wages: time series and yearly distributions, by
                         sex [41 graphs]
  income/
    gross_income/        Benefit-unit and individual gross income [43 graphs]
    gross_labour_income/
                         Benefit-unit and individual gross labour income
                         [28 graphs]
    capital_income/      Benefit-unit capital income, incl. share with none and
                         positive amounts only [28 graphs]
    pension_income/      Empty - no graphs produced
    disposable_income/   Benefit-unit disposable income, overall and by weekly
                         hours band [27 graphs]
    equivalised_disposable_income/
                         Equivalised disposable income [27 graphs]
    income_shares/       Income composition (levels and shares), <=65 / 66+ /
                         all [6 graphs]
                         (income folders: time series plus yearly
                         distributions)
  inequality/            Gini, P90/P10, P90/P50; net transfers, <=65 / 66+ /
                         all [6 graphs]
  poverty/               At-risk-of-poverty rate, ages 18-65 and 18+ [2 graphs]
  partnership/           Partnership status by age group and by children; entry
                         into and exit from partnership [11 graphs]
  children/              Number of children, newborns and young children
                         (18-65); births to women aged 18-40 [10 graphs]
  health/                Self-rated health: time series and distribution, by
                         sex and age group [6 graphs]
  disability/            Disability share, by sex and age group [5 graphs]
  alignment_targets/     Simulated vs target shares for the aligned processes
                         and the alignment adjustment factors, from
                         AlignmentStatistics.csv (not EU-SILC) [24 graphs]
  correlations/          Empty - no graphs produced
