# Nigerian presidential and heads-of-state speeches, 1960–2023

**Extended results** — [Reassessing Nigerian Presidential and Heads-of-State Speeches, 1960–2023](extension/README.md)

The extension tests the original topic comparison under 1,000 relabellings, compares 190 pairs using sentence embeddings and weighted words, and examines period, speaker, negation and topic stability. It includes a [dated source register](extension/sources.csv) and [reproduction instructions](extension/README.md#reproduction). Independent human validation remains open. The PDF report and figure book below cover the earlier replication.


[Read the 16-page report](Nigeria_speeches_report.pdf) · [Browse all 18 figures](Nigeria_speeches_figures.pdf) · [Download the speech-level data](updated/analysis_dataset.csv) · [Methods and sources](METHODS.md)

How did the language of Nigerian civilian and military leaders differ across 20 selected national addresses? This project revisits [Fowobaje et al. (2022)](https://doi.org/10.1007/s43545-022-00570-x) and extends the analysis through Bola Ahmed Tinubu’s inauguration on 29 May 2023. It covers **15 speakers and 39,478 words**. The report presents the updated findings alongside a separate replication of the published study.

In this collection, civilian addresses were longer and used more words associated with positive sentiment per 1,000 tokens. The analysis also revisits how the original study measured similarity. Reproducing the published coefficients revealed why the choice of calculation matters.

## What the speeches show

| Measure | Civilian | Military |
|---|---:|---:|
| Addresses | 12 | 8 |
| Total words | 26,689 | 12,789 |
| Mean words per address | 2,224.1 | 1,598.6 |
| Positive matches per 1,000 tokens | 92.3 | 79.4 |
| Negative matches per 1,000 tokens | 31.0 | 49.0 |
| Net positive matches per 1,000 tokens | 61.3 | 30.4 |
| Joy matches per 1,000 tokens | 29.5 | 14.6 |
| Mean of four unscaled sentiment scores | 63.47 | 15.61 |

[Speech lengths](updated/T1_length_by_group.csv) · [NRC rates](updated/NRC_group_per1000.csv) · [Four-dictionary scores](updated/sentiment_means.csv)

Each address has equal weight in the mean rates. The NRC Emotion Lexicon can assign several labels to one word. Rates count repeated occurrences and use all tokens in each speech as the denominator. The net rate subtracts negative from positive matches. The final row preserves the paper’s average of NRC, Bing, AFINN and Syuzhet scores. Their scales differ and longer speeches have more opportunities to score.

![Civilian and military addresses compared by total dictionary scores and average matches per 1,000 tokens](figures/05_groups.png)

**Context matters.** The NRC dictionary associates “government” with fear and negativity. Removing this word from the fear count reduces the civilian mean from 23.2 to 19.2 matches per 1,000 tokens and the military mean from 38.6 to 28.2. The [word exclusion check](checks/broad_term_sensitivity.csv) illustrates how terminology can affect a comparison. These measures describe vocabulary. They cannot establish a speaker’s emotional state, public reaction or the effect of a political system.

## Which addresses are included?

The [speech register](updated/T2_speeches.csv) records the occasion and delivery year separately from the original filename. It includes independence and transition addresses, a resignation and several broadcasts alongside inaugurations and accessions. Some texts are incomplete. This is a selected historical collection with repeated speakers and uneven coverage across periods.

| Civilian leader since 1999 | Addresses in the update |
|---|---|
| Olusegun Obasanjo | 1999 and 2003 inaugurations |
| Umaru Musa Yar’Adua | 2007 inauguration |
| Goodluck Jonathan | 2010 accession and 2011 inauguration |
| Muhammadu Buhari | 2015 inauguration and **12 June 2019 Democracy Day address** |
| Bola Ahmed Tinubu | 2023 inauguration |

The main analysis includes Buhari’s Democracy Day address. The [occasion comparison](checks/occasion_sensitivity.csv) repeats the descriptive analysis without it and separately for the 13 inaugural or accession speeches. In that subset the civilian and military net rates were 67.7 and 31.0 per 1,000 tokens. The [speaker check](checks/omit_one_speaker_C_minus_M.csv) removes each leader in turn, including all their appearances.

![Timeline of the 20 texts showing the occasion and the inaugural or accession subset](figures/S8_occasions.png)

### What changed from 2022?

The [crosswalk](checks/crosswalk.csv) links the 18 archived rows to the 20 updated records. The historical analysis retains the archived labels and repetitions so readers can trace differences.

- The archived Abacha row contained three copies of the address. The update counts it once, reducing its length from 2,685 to 895 words.
- The archived Jonathan record labelled 2010 contained his 2011 inauguration. The 2010 accession now has its own 512-word record.
- Tinubu’s 1,976-word inauguration extends coverage to 2023. Its closest lexical match was Jonathan’s 2011 inauguration (TF–IDF cosine 0.134), followed by Obasanjo’s 2003 address (0.132). The small difference provides little evidence of influence.
- All [18 published word and character counts](checks/paper_table2.csv) and [153 published pairwise similarities](checks/paper_table7.csv) were recovered, the latter to five decimal places.

## Vocabulary, topics and similarity

The cleaned [vocabulary](updated/terms.csv) has 4,913 distinct terms. “Government” appears 218 times in 19 speeches. The topic model uses the 2,060 terms present in at least two addresses. The [association table](updated/T5_associations.csv) measures how term counts vary across speeches. It cannot tell whether two words occur next to each other.

The [model search](updated/LDA_grid.csv) compared 2 through 50 topics with three seeded starts for each size. The highest training log likelihood occurred at 24 topics. Each of the 20 speeches had a different dominant topic. This suggests that the model largely separates individual texts and offers limited evidence about shared themes. The [five-topic](figures/S4_five_topics.png) and [25-topic](figures/S5_fixed25.png) fits show how much depends on the chosen model size.

**Why revisit Table 7?** The archived calculation ranked topics within each address and compared their numerical labels. Renumbering the same topics changed some similarities by as much as 0.197. The updated calculation compares the proportions assigned to each topic. Renumbering the topics consistently leaves these scores unchanged to numerical precision. The largest updated similarity across 190 pairs was 0.0001383. The near-zero values reflect how this model partitions a small collection. Speeches can still share vocabulary.

[Relabelling test](checks/topic_number_permutation.csv) · [All 190 topic comparisons](updated/pairs.csv) · [Lexical comparisons using TF–IDF](updated/TFIDF_pairs.csv) · [Lexical heatmap](figures/S6_words.png)

## Find the results

| Directory | Contents |
|---|---|
| [updated](updated/) | Main 20-speech analysis. Tables [1](updated/T1_length_by_group.csv), [2](updated/T2_speeches.csv), [3](updated/T3_repeated_speakers.csv), [4](updated/T4_thresholds.csv), [5](updated/T5_associations.csv), [6](updated/T6_topics.csv) and [7](updated/T7_cosine.csv) follow the paper’s questions. |
| [replication](replication/) | Historical 18-row analysis, including saved-model comparisons and a fresh model fit. |
| [code_match](code_match/) | The 20 texts processed using the archived cleaning rules to isolate preprocessing differences. |
| [figures](figures/) | Ten main and eight supplementary figures in PNG and vector PDF formats. |
| [checks](checks/) | Sensitivity analyses, published-table comparisons, transcript hashes and software versions. |
| [inputs](inputs/) | Speech metadata, administrative periods, published reference values and historical model outputs. |
| [code](code/) | R analysis and plotting scripts plus the Python report generator. |

## Reproduce the results

Download and extract the [repository ZIP](https://github.com/fowobajek/nigerian-presidential-speeches-1960-2023/archive/refs/heads/main.zip) or clone the repository. Run these commands from its root. **The public checks require only base R.**

```sh
Rscript --vanilla verify_results.R
```

This checks speech counts and lengths, sentiment rates, term counts, matrix dimensions, model grids, historical coefficients and cosine similarities. It exits with an error on a failed check. To refit the three selected models using the supplied count matrices, install the R packages `topicmodels` and `slam` and run the first command below. The optional second command refits all 343 candidates across the three analyses and takes longer.

```sh
Rscript --vanilla verify_results.R --refit
Rscript --vanilla verify_results.R --grid
```

Each `DTM_order.csv` records the one-based row and column of every nonzero count in the original fitting order. Keeping that order matters for numerical reproducibility. Compare your software with [the recorded R packages](checks/R_packages.csv) if results differ.

To rebuild the figures and PDF books, use R with ggplot2, dplyr, tidyr, patchwork, wordcloud and ragg, plus Python with ReportLab and pypdf. The original graphics use Arial and Cairo. These commands overwrite the corresponding outputs. The report’s narrative is specific to this dataset.

```sh
Rscript --vanilla code/figures.R
python3 code/report.py
```

**Access to the texts.** This release contains derived data. Repeating transcription, text cleaning and dictionary scoring from scratch requires the original 20 text files and the historical CSV. They are excluded from the public repository. See the [full workflow and transcript sources](METHODS.md) for filenames, source links, field definitions and the separate `run_analysis.R` workflow.

## Citation

When using these results, cite this repository with the commit you used and distinguish the 1960–2023 update from the original article.

Fowobaje, K. R., Mashood, L. O., Ekholuenetale, M. & Ibidoja, O. J. (2022). [Qualitative content analysis of Nigerian heads-of-state and presidents’ inaugural addresses: text mining, topic modelling and sentiment analysis](https://doi.org/10.1007/s43545-022-00570-x). *SN Social Sciences*, 2, 279. [Open full text](https://pmc.ncbi.nlm.nih.gov/articles/PMC9753883/)
