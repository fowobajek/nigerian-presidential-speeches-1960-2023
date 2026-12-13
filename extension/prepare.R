# Run from repository root with two paths to the original texts and a PRIVATE working folder.
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args)==2)
src <- args[1]; private <- args[2]
dir.create(private,recursive=TRUE,showWarnings=FALSE)
d <- read.csv("updated/analysis_dataset.csv")
h <- read.csv("checks/source_hashes.csv")
paths <- file.path(src,d$file)
stopifnot(identical(h$file,d$file),all(tools::md5sum(paths)==h$md5))
nrc <- subset(syuzhet::get_sentiment_dictionary("nrc"),lang=="english" & value==1)
pos <- tolower(nrc$word[nrc$sentiment=="positive"])
neg <- tolower(nrc$word[nrc$sentiment=="negative"])
bound <- stringi::stri_opts_brkiter(type="sentence",locale="en")
sentences <- list()
for (i in seq_len(nrow(d))) {
  f <- paths[i]
  raw <- rawToChar(readBin(f,"raw",n=file.size(f)))
  s <- iconv(raw,if(validUTF8(raw)) "UTF-8" else "CP1252","UTF-8")
  s <- gsub("\u00a0"," ",gsub("\r\n?","\n",sub("^\ufeff","",s)))
  s <- gsub("(?<=[a-z])\\.(?=[A-Z])",". ",s,perl=TRUE)
  s <- gsub("[[:space:]]+"," ",s)
  ss <- trimws(stringi::stri_split_boundaries(s,opts_brkiter=bound)[[1]])
  ss <- ss[grepl("[A-Za-z]",ss)]
  sentences[[i]] <- data.frame(id=d$id[i],sentence=seq_along(ss),text=ss)
}
write.csv(do.call(rbind,sentences),file.path(private,"sentences.csv"),row.names=FALSE,fileEncoding="UTF-8")
write.csv(data.frame(word=union(pos,neg),positive=as.integer(union(pos,neg)%in%pos),negative=as.integer(union(pos,neg)%in%neg)),file.path(private,"dictionary.csv"),row.names=FALSE)
print(stringi::stri_info()$ICU.version)
