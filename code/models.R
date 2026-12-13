source("code/data.R")
# All candidates are independent. Retain the winning fit and fixed K=25 for each start.
workers <- as.integer(Sys.getenv("SPEECH_WORKERS","3"))
for(nm in intersect(names(sets),strsplit(Sys.getenv("CORPORA","updated,replication,code_match"),",")[[1]])){
  mat <- dtms(sets[[nm]])$shared
  runs <- if(nm!="replication") 1:3 else 1L
  for(j in runs){
    jobs <- function(k) {
      seed <- 720000L+100L*j+k
      fit <- topicmodels::LDA(mat,k,method="VEM",control=list(seed=seed))
      ll <- as.numeric(logLik(fit))
      stopifnot(is.finite(ll))
      list(stats=data.frame(start=j,k=k,seed=seed,logLik=ll),fit=fit)
    }
    res <- parallel::mclapply(2:50,jobs,mc.cores=if(.Platform$OS.type=="windows")1L else workers,mc.set.seed=FALSE)
    stopifnot(all(vapply(res,is.list,logical(1))))
    grid <- bind_rows(lapply(res,'[[','stats'))
    r <- which.max(grid$logLik)
    message(nm, " start ", j, " selected K=",grid$k[r])
    saveRDS(list(grid=grid,peak=res[[r]]$fit,fixed=res[[24]]$fit,hash=tools::md5sum(c("inputs/SpeechesNG.csv","inputs/metadata.csv",paths))),sprintf("models/%s_%d.rds",if(nm=="replication")"baseline" else if(nm=="code_match") "updated" else "clean",j))
  }
}
