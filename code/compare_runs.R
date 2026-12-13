# Optional independent rerun check. Supply the path of a second unpacked, freshly fitted project.
suppressPackageStartupMessages(library(topicmodels))
other<-commandArgs(trailingOnly=TRUE)[1]
ff<-list.files("models",pattern="_[1-3].rds$",full.names=TRUE)
stopifnot(length(ff)==7L)
for(f in ff){
 a<-readRDS(f);b<-readRDS(file.path(other,f))
 stopifnot(identical(a$grid,b$grid),identical(a$peak@gamma,b$peak@gamma),identical(a$fixed@gamma,b$fixed@gamma))
 cat("All 49 log likelihoods and selected and fixed K=25 shares reproduced exactly:",basename(f),"\n")
}
