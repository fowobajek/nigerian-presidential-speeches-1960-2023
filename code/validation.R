source("code/data.R")
readtab<-function(f)read.csv(paste0(f,".csv"),check.names=FALSE)
# Per-address topic IDs are arbitrary. Check cosine invariance to a common relabelling.
gm<-as.matrix(readtab("updated/topic_shares")[,-1])
ri<-as.matrix(readtab("updated/topic_ids_in_rank_order")[,-1])
cosine<-function(z)tcrossprod(z/sqrt(rowSums(z*z)))
new<-cosine(gm);old<-cosine(ri)
set.seed(8711)
perm<-sample.int(ncol(gm))
new2<-cosine(gm[,perm])
old2<-cosine(matrix(perm[ri],nrow=nrow(ri)))
ii<-which(upper.tri(new),arr.ind=TRUE)
out<-data.frame(a=m$id[ii[,1]],b=m$id[ii[,2]],rank_cosine=old[ii],relabeled_rank_cosine=old2[ii],topic_cosine=new[ii],relabeled_topic_cosine=new2[ii])
csv(out,"checks/topic_number_permutation.csv")
stopifnot(max(abs(new-new2))<1e-12)
tab<-readtab('inputs/printed_T7_pairs')
arc<-readtab('checks/archive_similarity')
ord<-match(paste(a$id[tab$j],a$id[tab$i]),paste(arc$first,arc$second))
tab$computed<-arc$recovered[ord]
tab$absolute_error<-abs(tab$coefficient-tab$computed)
csv(tab,"checks/paper_table7.csv")
stopifnot(nrow(tab)==153,max(tab$absolute_error)<.00000501)
for(nm in names(sets)){
  t<-readtab(paste0(nm,"/T2_speeches"))
  grid<-readtab(paste0(nm,"/LDA_grid"))
  p<-as.matrix(readtab(paste0(nm,"/topic_shares"))[,-1])
  stopifnot(all(t$id==sets[[nm]]$id),all(table(grid$start)==49),ncol(p)==grid$k[which.max(grid$logLik)],max(abs(rowSums(p)-1))<1e-10)
  d<-as.matrix(readtab(paste0(nm,"/DTM_full"))[,-1])
  terms<-readtab(paste0(nm,"/terms"))
  stopifnot(all(colSums(d)[terms$term]==terms$count))
  if(nm=="updated")stopifnot(all(grepl("[a-z]",terms$term)),sum(t$words)==39478)
}
# With repeated tokens, remove the domain word ‘government’ (NRC fear and negative).
nr<-readtab("updated/NRC_per1000")
tokens<-strsplit(tolower(m$text),"[^A-Za-z']+")
gov<-sapply(tokens,function(w)sum(w=="government"))*1000/nr$tokens
z<-data.frame(group=m$group,negative=nr$negative,negative_without_government=nr$negative-gov,fear=nr$fear,fear_without_government=nr$fear-gov)
csv(z |> group_by(group) |> summarise(across(everything(),mean)),"checks/broad_term_sensitivity.csv")
csv(data.frame(file=m$file,analysis_id=m$id,delivery_year=m$record_year,occasion=m$occasion,group=m$group,accession_subset=m$core,
               csv_id=ifelse(m$id=="Jonathan 2010","",ifelse(m$id=="Jonathan 2011","Jonathan 2010",ifelse(m$id%in%a$id,m$id,"")))),"checks/crosswalk.csv")
cat("Validated source counts, grids, term totals, topic dimensions, proportions, Table 7 rounding and topic permutation.\n")
cat("Maximum change in rank-ID cosine:",max(abs(old-old2)),"\nMaximum change in probability cosine:",max(abs(new-new2)),"\n")
for(n in names(sets)){
  mat<-as.matrix(readtab(paste0(n,"/DTM_full"))[,-1])
  terms<-c("government","economic","economy")
  z<-bind_rows(lapply(terms,function(t){
    r<-cor(mat[,t],mat)[1,]
    v<-sort(r[names(r)!=t & r>=.65],decreasing=TRUE)
    data.frame(anchor=rep(t,length(v)),word=names(v),r=unname(v))
  }))
  csv(z,paste0(n,"/T5_economy_check.csv"))
}
scores<-readtab("updated/sentiment")
nr<-readtab("updated/NRC_per1000")
names(nr)[5:ncol(nr)]<-c("coverage_pct",paste0("rate_",names(nr)[6:ncol(nr)]))
all<-readtab("updated/T2_speeches") |>
 left_join(select(scores,-words,-group),by="id") |>
 left_join(select(nr,-group),by="id") |>
 left_join(readtab("updated/dominant") |> rename(dominant_terms=words),by="id") |>
 left_join(readtab("updated/topic_shares"),by="id")
stopifnot(nrow(all)==20,!anyDuplicated(all$id),all(complete.cases(select(all,-end,-elapsed_days))))
csv(all,"updated/analysis_dataset.csv")
pkgs<-c("topicmodels","tm","readr","tidytext","slam","syuzhet","dplyr","tidyr","SnowballC","wordcloud","ragg","ggplot2","patchwork","pdftools")
csv(data.frame(package=pkgs,version=sapply(pkgs,function(p)as.character(packageVersion(p)))),"checks/R_packages.csv")
