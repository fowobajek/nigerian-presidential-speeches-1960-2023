# Run from repository root. No raw texts needed.
suppressPackageStartupMessages({library(topicmodels);library(clue)})
readmat <- function(name) as.matrix(read.csv(paste0("updated/",name,".csv"),row.names=1,check.names=FALSE))
x <- readmat("DTM_shared")
ij <- as.matrix(read.csv("updated/DTM_order.csv"))
dt <- slam::simple_triplet_matrix(ij[,1],ij[,2],x[ij],nrow(x),ncol(x),dimnames=dimnames(x))
# Document-level normalised pointwise mutual information, averaged over 45 pairs.
npmi <- function(w) {
  m <- x[,w,drop=FALSE]>0
  p <- crossprod(m)/nrow(x)
  q <- outer(colMeans(m),colMeans(m))
  v <- log(p/q)/(-log(p))
  v[p==0] <- -1
  v[p==1] <- 0
  mean(v[upper.tri(v)])
}
fitone <- function(seed) {
  f <- LDA(dt,k=k,method="VEM",control=list(seed=seed))
  w <- terms(f,10)
  p <- posterior(f)$topics
  list(words=w,coh=apply(w,2,npmi),ll=as.numeric(logLik(f)),dom=length(unique(max.col(p,ties.method="first"))),peak=mean(apply(p,1,max)),id=seed)
}
out <- list()
for(k in c(3L,5L,8L,12L,20L,24L,25L)){
  fits <- parallel::mclapply(720000L+100L*(1:10)+k,fitone,mc.cores=if(.Platform$OS.type=="windows")1L else 3L,mc.set.seed=FALSE)
  bytopic <- do.call(rbind,lapply(fits,function(f)data.frame(k,seed=f$id,topic=1:k,npmi=f$coh,top10=apply(f$words,2,paste,collapse=" "))))
  runs <- do.call(rbind,lapply(fits,function(f)data.frame(k,seed=f$id,logLik=f$ll,mean_npmi=mean(f$coh),dominant=f$dom,mean_max_share=f$peak)))
  matched <- t(combn(1:10,2,function(pair){
    a <- fits[[pair[1]]]; b <- fits[[pair[2]]]
    overlap <- outer(1:k,1:k,Vectorize(function(i,j)length(intersect(a$words[,i],b$words[,j]))))
    j <- overlap/(20-overlap)
    ix <- as.integer(solve_LSAP(j,maximum=TRUE))
    c(k=k,seed1=a$id,seed2=b$id,mean_jaccard=mean(j[cbind(1:k,ix)]))
  }))
  colnames(matched) <- c("k","seed1","seed2","mean_jaccard")
  out[[as.character(k)]] <- list(bytopic=bytopic,runs=runs,matched=matched,
    diagnostics=data.frame(k,mean_npmi=mean(runs$mean_npmi),sd_npmi=sd(runs$mean_npmi),
      mean_jaccard=mean(matched[,4]),min_jaccard=min(matched[,4]),max_jaccard=max(matched[,4]),
      median_dominant=median(runs$dominant),mean_max_share=mean(runs$mean_max_share)))
  print(out[[as.character(k)]]$diagnostics)
}
for (nm in names(out[[1]])) write.csv(do.call(rbind,lapply(out,"[[",nm)),paste0("extension/topic_",nm,".csv"),row.names=FALSE)
