source("code/data.R")
library(syuzhet)
matcsv <- function(z,f) csv(data.frame(id=rownames(z),z,check.names=FALSE),f)
cosine <- function(z){
  u<-z/sqrt(rowSums(z*z))
  out<-tcrossprod(u)
  stopifnot(all(is.finite(out)),max(abs(diag(out)-1))<1e-8)
  out
}
pairs_df <- function(z){
  ij<-which(upper.tri(z),arr.ind=TRUE)
  data.frame(first=rownames(z)[ij[,1]],second=colnames(z)[ij[,2]],cosine=z[ij]) |> arrange(desc(cosine))
}
em <- c("anger","anticipation","disgust","fear","joy","sadness","surprise","trust","negative","positive")
methods4<-c("nrc","bing","afinn","syuzhet")
lex<-subset(get_sentiment_dictionary("nrc"),lang=="english" & value==1)
lex$word <- tolower(lex$word)
csv(data.frame(file=m$file,md5=unname(tools::md5sum(paths))),"checks/source_hashes.csv")
periods<-read.csv("inputs/periods.csv")
periods$elapsed_days<-as.integer(as.Date(periods$end)-as.Date(periods$start))
# Compare the archived and current text at the correct event, rather than matching labels blindly.
stopifnot(substr(a$text[10],1,5620)==substr(a$text[10],5621,11240),substr(a$text[10],1,5620)==substr(a$text[10],11241,16860))
stopifnot(startsWith(a$text[16],substr(m$text[m$id=="Jonathan 2011"],1,110)))
# Label archived values independently of the raw filenames.
ref<-read.csv("inputs/published_counts.csv")
ref$id<-paste(ref$speaker,ref$year)
ref<-ref[match(a$id,ref$id),]
stopifnot(identical(ref$id,a$id))
group_means<-function(df,cols) df |> group_by(group) |> summarise(n=n(),across(all_of(cols),mean))
record <- list()
for(nm in names(sets)){
  x<-sets[[nm]]
  put <- function(z,f) csv(z,file.path(nm,paste0(f,".csv")))
  putm <- function(z,f) matcsv(z,file.path(nm,paste0(f,".csv")))
  x$characters<-nchar(x$text)
  x$words<-lengths(strsplit(trimws(x$text),"\\s+"))
  if(nm=="replication"){
    zz<-data.frame(id=x$id,published_characters=ref$characters,rerun_characters=x$characters,published_words=ref$words,rerun_words=x$words)
    csv(zz,"checks/paper_table2.csv")
    stopifnot(all(x$characters==ref$characters),all(x$words==ref$words))
  }
  t1<-x |> group_by(group) |> summarise(n=n(),characters=sum(.data$characters),words_total=sum(words),mean_characters=characters/n,mean_words=words_total/n,median_words=median(words))
  put(t1,"T1_length_by_group")
  t2<-select(x,-text)
  if(nm=="updated") t2<-left_join(t2,periods,by="id")
  put(t2,"T2_speeches")
  put(x |> group_by(speaker) |> summarise(speeches=n(),mean_characters=mean(characters),mean_words=mean(words)) |> filter(speeches>1),"T3_repeated_speakers")
  dt<-dtms(x)
  d<-as.matrix(dt$full)
  freq<-sort(colSums(d),decreasing=TRUE)
  vocab<-data.frame(term=names(freq),count=as.integer(freq),documents=colSums(d>0)[names(freq)],per1000=1000*freq/sum(x$words))
  put(vocab,"terms")
  putm(d,"DTM_full");putm(as.matrix(dt$shared),"DTM_shared")
  # Preserve the order of nonzero entries for VEM refits from the CSV matrices.
  csv(data.frame(document=dt$shared$i,term=dt$shared$j),file.path(nm,"DTM_order.csv"))
  detail<-function(items,mode) bind_rows(lapply(names(items),function(k){
    y<-items[[k]]
    data.frame(version=mode,matrix=k,speeches=nrow(y),terms=ncol(y),occurrences=sum(y$v),sparsity_pct=100*(1-length(y$v)/prod(dim(y))))
  }))
  put(bind_rows(detail(dt,if(nm=="updated")"unicode" else "archived-code"),detail(dtms(x,TRUE),"stemmed_min4")),"matrix_summary")
  put(bind_rows(lapply(c(221,150,100,80,60,50),function(th){
    u<-names(freq)[freq>=th];data.frame(minimum=th,n=length(u),terms=paste(u,collapse=", "))
  })),"T4_thresholds")
  # Pearson correlations across speeches. Break tied correlations alphabetically.
  anchors<-names(freq)[freq>=60]
  assoc<-function(z) {
    r<-cor(z[,anchors,drop=FALSE],z)
    bind_rows(lapply(anchors,function(term){
      v<-r[term,];keep<-names(v)!=term & v>=0.65
      ac<-data.frame(anchor=rep(term,sum(keep)),term=names(v)[keep],r=unname(v[keep]),document_frequency=as.integer(colSums(d>0)[names(v)[keep]]))
      ac |> arrange(desc(r),term) |> mutate(rank=row_number())
    }))
  }
  ac<-assoc(d);put(ac,"all_associations")
  put(ac |> filter(rank<=10),"T5_associations")
  put(assoc(d/x$words*1000) |> filter(rank<=10),"T5_rates_sensitivity")
  # Match syuzhet's document-level scoring. Also count repeated NRC tokens separately.
  emo<-get_nrc_sentiment(x$text)
  pol<-sapply(methods4,function(f) get_sentiment(x$text,method=f))
  s<-data.frame(x[,c("id","group","words")],emo,pol,average=rowMeans(pol),sum_per_word=rowSums(pol)/x$words)
  stopifnot(all(s$nrc==s$positive-s$negative+as.integer(grepl("\\btrue\\b",tolower(x$text)))) )
  put(s,"sentiment")
  put(s |> group_by(group) |> summarise(across(all_of(em),sum)),"NRC_totals")
  put(group_means(s,c(em,methods4,"average")),"sentiment_means")
  putm(cor(pol,method="spearman"),"lexicon_spearman")
  tokens<-strsplit(tolower(x$text),"[^A-Za-z']+")
  tokens<-lapply(tokens,function(z)z[nzchar(z)])
  counts<-sapply(em,function(e) vapply(tokens,function(z)sum(z %in% lex$word[lex$sentiment==e]),integer(1)))
  denom<-lengths(tokens)
  matched<-vapply(tokens,function(z)sum(z %in% lex$word),integer(1))
  nr<-data.frame(x[,c("id","group")],tokens=denom,matched,coverage_pct=100*matched/denom,1000*counts/denom)
  nr$net<-nr$positive-nr$negative
  put(data.frame(x[,c("id","group")],counts),"NRC_occurrences")
  put(nr,"NRC_per1000")
  put(group_means(nr,c(em,"net","coverage_pct")),"NRC_group_per1000")
  if(nm=="updated"){
    # Equal weight to each address. These are descriptive checks, not independent samples.
    groups<-list(main=seq_len(nrow(x)),accession_subset=which(x$core=="yes"),without_Democracy_Day=which(x$id!="Buhari 2019"))
    csv(bind_rows(lapply(names(groups),function(g){
      j<-groups[[g]]
      group_means(cbind(nr[j,],s[j,c("words","average")]),c("words","average",em,"net")) |> mutate(sample=g)
    })),"checks/occasion_sensitivity.csv")
    csv(bind_rows(lapply(unique(x$speaker),function(w){
      mm<-group_means(nr[x$speaker!=w,],c(em,"net"))
      data.frame(omitted=w,mm[1,c(em,"net")]-mm[2,c(em,"net")])
    })),"checks/omit_one_speaker_C_minus_M.csv")
  }
  # Sparse-term sensitivity. Cosine on TF-IDF uses lexical rather than model-based similarity.
  tf<-as.matrix(weightTfIdf(dt$full))
  putm(cosine(tf),"TFIDF_cosine")
  put(pairs_df(cosine(tf)),"TFIDF_pairs")
  record[[nm]]<-list(x=x,s=s,nr=nr,freq=vocab)
}
saveRDS(record,"models/descriptives.rds")
# Check whether the paper's archived similarity can be recovered without a refit.
loadtab<-function(f)as.matrix(read.csv(file.path("inputs",f),check.names=FALSE)[,-1])
rank_ids<-t(loadtab("LDAGibbsTopicNumberDocuments.csv"))
gamma0<-loadtab("LDAGibbsTopicProbabilities.csv")
old_matrix<-loadtab("Document Cohesion.csv")
rownames(rank_ids)<-rownames(gamma0)<-a$id
stopifnot(all(apply(gamma0,1,which.max)==rank_ids[,1]),max(abs(rowSums(gamma0)-1))<1e-7)
orig<-cosine(rank_ids); corrected<-cosine(gamma0)
stopifnot(max(abs(orig-old_matrix),na.rm=TRUE)<=0.0000051)
matcsv(orig,"replication/T7_saved_rank_cosine.csv")
matcsv(corrected,"replication/archived_weight_cosine.csv")
ii<-which(lower.tri(orig),arr.ind=TRUE)
csv(data.frame(first=a$id[ii[,2]],second=a$id[ii[,1]],archive=old_matrix[ii],recovered=orig[ii],difference=orig[ii]-old_matrix[ii],probability_cosine=corrected[ii]),"checks/archive_similarity.csv")
