suppressPackageStartupMessages({library(tm);library(topicmodels);library(dplyr)})
options(stringsAsFactors=FALSE,scipen=12)
csv <- function(x,path) write.csv(x,path,row.names=FALSE,fileEncoding="UTF-8",na="")
readtext <- function(f){
  x <- rawToChar(readBin(f,"raw",n=file.size(f)))
  x <- iconv(x,if(validUTF8(x)) "UTF-8" else "CP1252","UTF-8")
  x <- sub("^\ufeff","",x)
  stopifnot(!is.na(x),nzchar(x),!grepl("\ufffd",x))
  gsub("\u00a0"," ",gsub("\r\n?","\n",x))
}
m <- read.csv("inputs/metadata.csv",fileEncoding="UTF-8")
src <- "inputs/speeches"
if (!dir.exists(src) || !file.exists("inputs/SpeechesNG.csv")) {
  stop("The full run requires the original transcripts and archival CSV. See METHODS.md or run Rscript --vanilla verify_results.R for public checks.")
}
dir.create("models",showWarnings=FALSE)
stopifnot(nrow(m)==20,!anyDuplicated(m$file),setequal(m$file,list.files(src,"^[^_]+_[0-9]{4}\\.txt$")))
paths <- file.path(src,m$file)
m$year <- as.integer(sub("^.*_(....).txt$","\\1",m$file))
m$speaker <- sub("_.*","",m$file)
m$id <- paste(m$speaker,m$year)
m$text <- vapply(paths,readtext,character(1),USE.NAMES=FALSE)
stopifnot(!anyDuplicated(m$text))
a <- as.data.frame(readr::read_csv("inputs/SpeechesNG.csv",locale=readr::locale(encoding="Latin1"),show_col_types=FALSE,trim_ws=FALSE))
names(a) <- c("group","year","speaker","text")
a$id <- paste(a$speaker,a$year)
stopifnot(nrow(a)==18,!anyDuplicated(a$id))
dtms <- function(x,stem=FALSE){
  z <- x$text
  if(isTRUE(attr(x,"clean"))){
    # Keep words either side of sentence breaks, joined list numbers and dashes distinct.
    z <- gsub("(?<=[a-z])\\.(?=[A-Z])",". ",z,perl=TRUE)
    z <- gsub("[0-9]+|[\\p{Pd}…:;/]"," ",z,perl=TRUE)
    z <- removePunctuation(z,ucp=TRUE)
  }
  z <- tolower(z)
  z <- removeWords(removePunctuation(removeNumbers(z)),tidytext::stop_words$word)
  z <- stripWhitespace(trimws(z))
  co <- Corpus(DataframeSource(data.frame(doc_id=x$id,text=z)))
  ctr <- if(stem) list(stemming=TRUE,wordLengths=c(4L,Inf)) else list()
  one <- DocumentTermMatrix(co,control=ctr)
  two <- DocumentTermMatrix(co,control=c(ctr,list(bounds=list(global=c(2,Inf)))))
  stopifnot(identical(rownames(one),x$id),all(slam::row_sums(two)>0))
  list(full=one,shared=two)
}
sets <- list(updated=m,replication=a)
# The original CSV contains nonbreaking spaces, particularly in Obasanjo 2003.
# Treat these as word breaks across platforms while keeping character counts intact.
a$text <- gsub("\u00a0"," ",a$text)
sets$replication <- a

sets$code_match <- m
attr(sets$updated,"clean") <- TRUE
