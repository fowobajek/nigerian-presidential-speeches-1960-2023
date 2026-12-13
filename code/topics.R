source("code/data.R")
matcsv <- function(z,f) csv(data.frame(id=rownames(z),z,check.names=FALSE),f)
cosine <- function(z)tcrossprod(z/sqrt(rowSums(z*z)))
for(nm in names(sets)){
  x<-sets[[nm]]
  fits<-if(nm!="replication")lapply(1:3,function(j)readRDS(sprintf("models/%s_%d.rds",if(nm=="code_match")"updated" else "clean",j))) else list(readRDS("models/baseline_1.rds"))
  grid<-bind_rows(lapply(fits,'[[','grid'))
  stopifnot(all(table(grid$start)==49),all(is.finite(grid$logLik)),all(vapply(fits,function(f)identical(unname(f$hash),unname(tools::md5sum(c("inputs/SpeechesNG.csv","inputs/metadata.csv",paths)))),logical(1))))
  csv(grid,file.path(nm,"LDA_grid.csv"))
  best<-grid$start[which.max(grid$logLik)]
  cat(nm,"selected start",best,"K",fits[[best]]$peak@k,"\n")
  writefit<-function(fit,tag){
    out<-function(f)file.path(nm,paste0(tag,f,".csv"))
    g<-posterior(fit)$topics
    k<-ncol(g)
    colnames(g)<-sprintf("T%02d",seq_len(k))
    stopifnot(identical(rownames(g),x$id),max(abs(rowSums(g)-1))<1e-6)
    w<-t(topicmodels::terms(fit,10))
    colnames(w)<-paste0("word",1:10)
    wt<-exp(fit@beta)
    w10<-data.frame(topic=colnames(g),mean_share=colMeans(g),w)
    csv(w10,out("T6_topics"))
    csv(bind_rows(lapply(seq_len(k),function(i){ii<-order(-wt[i,])[1:10];data.frame(topic=colnames(g)[i],rank=1:10,term=fit@terms[ii],p=wt[i,ii])})),out("topic_word_weights"))
    matcsv(g,out("topic_shares"))
    ri<-t(get_topics(fit,k))
    rownames(ri)<-x$id;colnames(ri)<-paste0("rank",1:k)
    matcsv(ri,out("topic_ids_in_rank_order"))
    sim<-cosine(g);legacy<-cosine(ri)
    matcsv(sim,out("T7_cosine"))
    matcsv(legacy,out("legacy_rank_cosine"))
    matcsv(as.matrix(dist(g)),out("euclidean_distance"))
    ij<-which(upper.tri(sim),arr.ind=TRUE)
    ab<-data.frame(first=x$id[ij[,1]],second=x$id[ij[,2]],cosine=sim[ij],legacy=legacy[ij]) |> arrange(desc(cosine))
    csv(ab,out("pairs"))
    dom<-apply(g,1,which.max)
    csv(data.frame(id=x$id,topic=colnames(g)[dom],share=apply(g,1,max),words=apply(w[dom,1:4],1,paste,collapse=", ")),out("dominant"))
    message(tag,k," topics, ",length(unique(dom))," dominant; ",sum(apply(g,1,max)>.95)," over .95; peak ",round(max(ab$cosine),6))
    invisible(sim)
  }
  selected<-writefit(fits[[best]]$peak,"")
  fixed<-writefit(fits[[which.max(sapply(fits,function(u)as.numeric(logLik(u$fixed))))]]$fixed,"K25_")
  if(nm=="updated"){
    # A smaller, deliberately illustrative fit, not a second selection criterion.
    sm<-LDA(dtms(sets$updated)$shared,5,control=list(seed=720105L))
    stopifnot(abs(as.numeric(logLik(sm))-grid$logLik[grid$seed==720105])<1e-6)
    writefit(sm,"K05_")
    st<-lapply(fits,function(z)cosine(z$peak@gamma))
    ij<-which(upper.tri(selected),arr.ind=TRUE)
    sg<-data.frame(first=x$id[ij[,1]],second=x$id[ij[,2]],sapply(st,function(u)u[ij]))
    names(sg)[3:5]<-paste0("start",1:3)
    csv(sg,"checks/peak_similarity_by_start.csv")
    csv(bind_rows(lapply(seq_along(fits),function(i){
      gg<-fits[[i]]$peak@gamma
      data.frame(start=i,K=ncol(gg),logLik=max(fits[[i]]$grid$logLik),dominant_topics=length(unique(apply(gg,1,which.max))),n_above_95=sum(apply(gg,1,max)>.95),largest_pair=max(st[[i]][ij]),median_pair=median(st[[i]][ij]))
    })),"checks/topic_stability.csv")
  }
}
old<-read.csv("inputs/LDA_Topics.csv",header=FALSE,fill=TRUE,check.names=FALSE)
oldterms<-rbind(t(old[2:11,2:13]),t(old[13:22,2:14]))
stopifnot(nrow(oldterms)==25,all(nzchar(oldterms)))
colnames(oldterms)<-paste0("word",1:10)
csv(data.frame(topic=1:25,oldterms),"replication/T6_archived_terms.csv")
capture.output(sessionInfo(),file="checks/R_session.txt")
