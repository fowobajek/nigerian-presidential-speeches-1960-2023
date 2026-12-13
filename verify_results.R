# Run from the repository root. No transcripts, network access or file writes.
options(stringsAsFactors = FALSE)
args <- commandArgs(trailingOnly = TRUE)
stopifnot(all(args %in% c("--refit", "--grid")))
refit <- length(args) > 0
if (refit) suppressPackageStartupMessages(library(topicmodels))
tab <- function(path) read.csv(paste0(path, ".csv"), check.names = FALSE,
                               fileEncoding = "UTF-8", na.strings = "")
matrix_csv <- function(path) {
  x <- tab(path)
  rownames(x) <- x[[1]]
  as.matrix(x[-1])
}
near <- function(x,y,tol=1e-10) {
  stopifnot(identical(dim(x),dim(y)), length(x)==length(y), max(abs(x-y)) < tol)
}
cosine <- function(x) tcrossprod(x/sqrt(rowSums(x*x)))
d <- tab("updated/analysis_dataset")
stopifnot(nrow(d)==20, !anyDuplicated(d$id), length(unique(d$speaker))==15,
          sum(d$words)==39478, sum(d$core=="yes")==13,
          all(d$file==tab("inputs/metadata")$file), sum(d$group=="Civilian")==12,
          sum(d$group=="Military")==8, grepl("Democracy Day",d$occasion[d$id=="Buhari 2019"]))
near(d$average, rowMeans(d[c("nrc","bing","afinn","syuzhet")]))
hits <- tab("updated/NRC_occurrences")
stopifnot(identical(hits$id,d$id))
for (nm in names(hits)[-(1:2)]) near(1000*hits[[nm]]/d$tokens,d[[paste0("rate_", nm)]])
near(d$rate_positive-d$rate_negative,d$rate_net)
rates <- tab("updated/NRC_group_per1000")
for (i in seq_len(nrow(rates))) {
  z <- d[d$group==rates$group[i],]
  stopifnot(nrow(z)==rates$n[i])
  for (nm in c(names(hits)[-(1:2)], "net")) near(mean(z[[paste0("rate_",nm)]]),rates[[nm]][i])
}
print(rates[c("group","n","positive","negative","net")],row.names=FALSE)
historical <- tab("inputs/printed_T7_pairs")
ids <- matrix_csv("replication/T7_saved_rank_cosine")
ij <- as.matrix(historical[c("i","j")])
stopifnot(nrow(ij)==153, !anyDuplicated(ij,MARGIN=1), all(ij[,1]>ij[,2]))
near(round(ids[ij],5),historical$coefficient)
cat("All 153 historical pairs match to five decimal places.\n")
for (nm in c("updated","code_match","replication")) {
  path <- function(key) file.path(nm,key)
  counts <- matrix_csv(path("DTM_full"))
  shared <- matrix_csv(path("DTM_shared"))
  terms <- tab(path("terms"))
  near(colSums(counts)[terms$term],terms$count)
  near(colSums(counts>0)[terms$term],terms$documents)
  stopifnot(setequal(colnames(shared),colnames(counts)[colSums(counts>0)>=2]))
  near(counts[,colnames(shared)],shared)
  if (nm=="updated") {
    stopifnot(identical(rownames(shared),d$id),ncol(shared)==2060,ncol(counts)==4913,
              sum(counts[,"government"])==218)
    tfidf <- sweep(counts/rowSums(counts),2,log2(nrow(counts)/colSums(counts>0)),"*")
    near(cosine(tfidf),matrix_csv(path("TFIDF_cosine")))
  }
  grid <- tab(path("LDA_grid"))
  peak <- which.max(grid$logLik)
  shares <- matrix_csv(path("topic_shares"))
  stopifnot(nrow(grid)==if(nm=="replication") 49 else 147,
            all(vapply(split(grid$k,grid$start),function(x) identical(sort(x),2:50),logical(1))),
            identical(rownames(shares),rownames(shared)),ncol(shares)==grid$k[peak])
  near(rowSums(shares),rep(1,nrow(shares)))
  near(cosine(shares),matrix_csv(path("T7_cosine")))
  coords <- as.matrix(tab(path("DTM_order")))
  stopifnot(nrow(coords)==sum(shared>0),!anyDuplicated(coords,MARGIN=1),all(shared[coords]>0))
  cat(sprintf("%s passed. %d speeches, %d fits, selected K = %d.\n",nm,nrow(shares),nrow(grid),grid$k[peak]))
  if (refit) {
    # Column-major conversion of a dense matrix changes the order used in fitting.
    x <- slam::simple_triplet_matrix(coords[,1],coords[,2],shared[coords],
                                    nrow(shared),ncol(shared),dimnames=dimnames(shared))
    jobs <- if ("--grid" %in% args) seq_len(nrow(grid)) else peak
    for (j in jobs) {
      fit <- LDA(x,k=grid$k[j],method="VEM",control=list(seed=grid$seed[j]))
      err <- abs(as.numeric(logLik(fit))-grid$logLik[j])
      if (err>1e-5) stop(sprintf("%s K=%d seed=%d likelihood discrepancy %.7g. Check R and package versions.",nm,grid$k[j],grid$seed[j],err))
      if (j==peak) near(posterior(fit)$topics,shares,1e-7)
    }
    cat("Verified",length(jobs),"refit(s) and selected topic shares.\n")
  }
}
cat("All requested checks passed.\n")
