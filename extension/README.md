# Reassessing Nigerian Presidential and Heads-of-State Speeches, 1960–2023: A Reproducibility Study of Sentiment, Topic Modelling and Semantic Similarity

This directory contains additional analyses for the [historical replication and extension](../README.md). These are research outputs. The published article is [Fowobaje et al. (2022)](https://doi.org/10.1007/s43545-022-00570-x). The repository’s earlier PDF report covers the first analytical run. This directory adds the following tests.

## How to read the results

### 1. Does a topic number carry information about similarity?

With the archived 25-topic model held fixed, the rank-ordered topic numbers reproduce the 153 original cosines. Their mean was 0.763. Even two independent uniformly random orderings of the same K labels have expected cosine 3(K + 1) / [2(2K + 1)], or 0.765 at K = 25. Each ranking has the same squared length, the sum of the first K squared integers. Its expected dot product with an independent ordering is K times the square of the mean label.

We applied the same random permutation of the labels to all 18 documents 1,000 times. The median of the largest change across pairs in each iteration was 0.191. Applying the corresponding column permutation to topic proportions changed no similarity by as much as 10⁻¹². This experiment on the archived fit is separate from the single relabelling check on the 20-text update.

[Historical comparison](../checks/archive_similarity.csv) · [Permutation results](permutations.csv) · [Vector figure](F1_archive.pdf)

![Cosine distributions from ranked labels and probabilities in the original model](F1_archive.png)

### 2. Are the dates and occasions comparable?

The [source register](sources.csv) contains one entry per speech, including event type, date precision and a transcript or archival reference. The occasions were checked against openings, transcript headings and event records. These checks do not certify every transcribed word. Where sources report a month alone or give different days we retain month precision. Stable file identifiers preserve older years. Delivery years drive all temporal analyses. The June 2019 Democracy Day address is in the main comparison and outside the 13-text subset.

### 3. How sensitive is sentiment to period and speaker?

The mean civilian minus military difference in net positive NRC matches was 30.9 per 1,000 tokens. The association with delivery year was positive overall (Spearman’s ρ = 0.380), but weakly negative before 1999 (−0.161) and from 1999 (−0.143). The eight later speeches are all civilian. No causal inference about political office or period follows.

Across successive civilian addresses, net matches increased by 12.1 for Obasanjo and 23.1 for Buhari and decreased by 12.0 for Jonathan. Only Obasanjo’s two occasions were both inaugurations. The [within-speaker table](within.csv) also contains the four comparisons between military and civilian roles.

[Time comparisons](time.csv) · [Group contrasts](group_gaps.csv) · [Vector figure](F2_time.pdf)

![Net dictionary matches by delivery year and type of administration](F2_time.png)

### 4. What changes when negation is considered?

[Negation checks](negation.csv) reverse a signed word after an odd number of defined negators in the preceding one, three or five tokens. Scope ends at a sentence boundary, specified punctuation or a contrast marker. The three-token window reversed 115 signed matches. Across windows, the group gap was 30.7–31.7 per 1,000 tokens. The [code](scope.py) specifies all cues and verifies the unmodified scores against the original per-speech rates.

Independent human ratings have not been collected. The [audit key](audit_key.csv) contains scores, hashes and segment identifiers without excerpts. Keep this key hidden from readers. Five segments per speech are selected without replacement from segments of 6–45 tokens. The ordered targets are positive, negative, affected by negation, net zero and unrestricted. If a target is empty, the draw uses the remaining pool. Three draws used this fallback. The sample is enriched for difficult cases and cannot estimate population accuracy. The proposed categories are affirmative (+1), neutral or mixed (0) and adverse (−1). After two readers independently code the private forms, the agreement script prints confusion matrices, proportion agreement and unweighted Cohen’s kappa. Do not commit the forms or texts.

### 5. Are the topics stable?

At seven model sizes we fitted ten starts each, reusing the three initial seeds and adding seven per size. The 70 fits include 21 settings from the earlier grid. [Coherence](topic_bytopic.csv) averages normalised pointwise mutual information over 45 pairs of top-ten words per topic using document presence. Absent pairs score −1 and ubiquitous pairs 0. Stability uses optimal one-to-one matching of topics by top-ten Jaccard overlap across every pair of starts. A coherent set of words may still describe a single speech.

[Diagnostics by size](topic_diagnostics.csv) · [All starts](topic_runs.csv) · [315 matched comparisons](topic_matched.csv)

### 6. Which texts are close by meaning and by vocabulary?

All 1,846 English sentence segments were encoded locally with [all-MiniLM-L6-v2](https://huggingface.co/sentence-transformers/all-MiniLM-L6-v2). We mean-pooled unmasked tokens and unit-normalised each segment. The primary speech vector is its normalised mean over segments. Sensitivities weight by wordpieces, exclude short segments or subtract the corpus mean from the primary vectors before calculating cosines. No segment needed splitting at the 254-wordpiece content limit.

Jonathan 2011 and Tinubu 2023 ranked first by mean sentence embeddings and eighth by TF–IDF. The strongest lexical pair was Abdulsalami 1998 and Obasanjo 1999. The two rankings correlated at 0.629 across 190 pairs and shared four top-ten pairs. Pair observations overlap. Speaker deletion recomputes rank summaries after removing all affected pairs, with vectors held fixed. Neither word overlap nor embedding proximity establishes influence.

[Speech pairs](pairs.csv) · [Ranking sensitivity](similarity.csv) · [Segment counts](segmentation.csv) · [Vector figure](F3_similarity.pdf)

![Lexical and embedding cosines for the same 190 pairs](F3_similarity.png)

## Reproduction

Run at repository root in a fresh checkout. Verification is read-only. Rebuilding replaces the corresponding tables and figures. The numerical environment used R 4.6.1 and Python 3.12. See [R versions](../checks/R_packages.csv) plus clue 0.3-68 and stringi 1.8.9 with ICU 71.1. The Python versions are in [requirements.txt](requirements.txt).

```sh
python3 -m pip install -r extension/requirements.txt
Rscript --vanilla verify_results.R
python3 extension/verify.py
# Rebuild with public inputs
Rscript --vanilla extension/topics.R
python3 extension/compare.py
python3 extension/figures.py
python3 extension/verify.py
```

The public files include three sets of 20 speech-level vectors, the count matrices and per-speech negation counts. Rebuilding these inputs needs the exact [transcript files](../checks/source_hashes.csv) in a private folder. Use a separate working directory outside the clone for the transcripts, dictionary, reader forms and model. Download [tokenizer.json](https://huggingface.co/sentence-transformers/all-MiniLM-L6-v2/resolve/1110a243fdf4706b3f48f1d95db1a4f5529b4d41/tokenizer.json) and [model.onnx](https://huggingface.co/sentence-transformers/all-MiniLM-L6-v2/resolve/1110a243fdf4706b3f48f1d95db1a4f5529b4d41/onnx/model.onnx) to that working directory. The encoding script verifies both SHA-256 values before local inference.

```sh
Rscript --vanilla extension/prepare.R ../transcripts ../private
python3 extension/scope.py ../private
python3 extension/encode.py ../private
python3 extension/compare.py
python3 extension/verify.py
# Only after independent coding
python3 extension/agreement.py ../private/reviewer_A.csv ../private/reviewer_B.csv
```

The model files, individual sentence vectors, reader excerpts and original speeches are excluded. Reruns on different platforms may differ at floating-point precision or at sentence boundaries. See the [earlier methods](../METHODS.md) for historical input requirements.
