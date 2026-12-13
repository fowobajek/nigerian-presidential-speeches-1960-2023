suppressPackageStartupMessages({library(ggplot2);library(dplyr);library(tidyr);library(patchwork)})
readtab<-function(f)read.csv(paste0("updated/",f,".csv"),check.names=FALSE)
ink<-"#102D42";teal<-"#00776F";rust<-"#B54C16";blue<-"#3666A0";mute<-"#446170"
pal<-c(Civilian=teal,Military=rust)
t2<-readtab("T2_speeches")
ids<-t2$id
lbl<-setNames(paste(t2$display,t2$record_year),ids)
lbl["Azikiwe 1963"]<-"Azikiwe 1960 (GG)"
lbl["Buhari 2019"]<-"Buhari 2019 (DD)"
lbl["Shonekan 1993"]<-"Shonekan 1993 (R)"
lbl["Balewa 1960"]<-"Balewa 1960 (PM)"
keynote<-"DD = Democracy Day   ·   GG = Governor-General   ·   PM = Prime Minister   ·   R = Resignation. Dates refer to the texts."
base<-theme_minimal(base_family="Arial",base_size=12)+theme(
 plot.title=element_text(size=18,face="bold",colour=ink,margin=margin(b=6)),plot.subtitle=element_text(size=11,colour=mute,margin=margin(b=11)),
 plot.title.position="plot",plot.caption.position="plot",plot.caption=element_text(size=9,hjust=0,colour=mute,margin=margin(t=9)),
 plot.margin=margin(14,18,14,14),axis.title=element_blank(),axis.text=element_text(colour=ink,size=10.6),
 panel.grid.minor=element_blank(),panel.grid.major=element_line(colour="#E2EBEF",linewidth=.35),legend.position="top",legend.title=element_blank(),
 legend.justification="left",legend.margin=margin(0,0,4,0),strip.text=element_text(colour=ink,face="bold",size=11))
theme_set(base)
out<-function(id,p,w=10.5,h=7){
 f<-paste0("figures/",id)
 ggsave(paste0(f,".png"),p,device=ragg::agg_png,width=w,height=h,dpi=300,bg="white")
 ggsave(paste0(f,".pdf"),p,device=grDevices::cairo_pdf,width=w,height=h,bg="white")
}
cf<-function(x)format(x,scientific=FALSE,trim=TRUE,big.mark=",")
dot<-function(vals,title,sub,fmt=cf){
 z<-transform(t2,y=factor(id,levels=rev(ids)),val=vals)
 ggplot(z,aes(val,y))+geom_vline(xintercept=0,colour=mute,linewidth=.35)+
 geom_segment(aes(xend=0,yend=y,colour=group),alpha=.42,linewidth=.8)+
 geom_point(aes(colour=group,shape=group),size=3.1)+
 geom_text(aes(label=fmt(val)),colour=ink,hjust=0,nudge_x=max(vals)*.034,size=3.55,family="Arial")+
 scale_colour_manual(values=pal)+scale_shape_manual(values=c(16,17))+
 scale_x_continuous(labels=cf,expand=expansion(mult=c(.025,.15)))+scale_y_discrete(labels=lbl)+
 labs(title=title,subtitle=sub,caption=keynote)+theme(panel.grid.major.y=element_blank())
}
out("01_characters",dot(t2$characters,"Characters in each address","Unicode characters including spaces and line breaks. The Azikiwe text ends before the full address does."),10.5,7.6)
out("02_words",dot(t2$words,"Words in each address","One point per file. Numbers and hyphenated expressions count as words when separated by spaces."),10.5,7.6)
# Use the same frequency rule for both clouds. Cap at 100 legible terms.
for(j in 1:2){
 v<-readtab("terms")
 if(j==2)v<-subset(v,documents>=2)
 if(j==2) v<-v[order(-v$documents,-v$count,v$term),]
 v<-head(subset(v,count>=3),100)
 id<-c("03_cloud_full","04_cloud_shared")[j]
 write.csv(v,paste0("updated/",id,".csv"),row.names=FALSE)
 for(ext in c("png","pdf")){
  f<-paste0("figures/",id,".",ext)
  if(ext=="png") ragg::agg_png(f,width=10.5,height=6.3,units="in",res=300) else grDevices::cairo_pdf(f,width=10.5,height=6.3)
  par(family="Arial",mar=c(1.7,.3,2.9,.3))
  set.seed(4231)
  wordcloud::wordcloud(v$term,if(j==1)v$count else v$documents,scale=if(j==1)c(3,.67) else c(1.75,.48),random.order=FALSE,rot.per=.12,colors=c("#4C697C",blue,teal,ink),min.freq=3)
  mtext(c("Most frequent words across all speeches","Words used across the widest range of speeches")[j],3,line=.6,adj=.04,col=ink,font=2,cex=1.35)
  mtext(c("Top 100 terms by count. Type size reflects frequency within this panel.","Shared vocabulary. Size shows the number of speeches containing each term. Ties use total frequency.")[j],1,line=.1,col=mute,cex=.88)
  dev.off()
 }
}
em<-c("positive","negative","trust","anticipation","joy","fear","sadness","anger","surprise","disgust")
tot<-readtab("NRC_totals")
rate<-readtab("NRC_group_per1000")
long<-function(z,fields=em)z |> pivot_longer(all_of(fields),names_to="key",values_to="value")
p5<-function(z,title){
 u<-long(z)
 u$key<-factor(u$key,levels=rev(em))
 ggplot(u,aes(value,key,colour=group,shape=group))+geom_segment(data=u |> select(key,value,group) |> pivot_wider(names_from=group,values_from=value),aes(x=Civilian,xend=Military,y=key,yend=key),inherit.aes=FALSE,linewidth=1.1,colour="#BDD2D6")+
 geom_point(size=3.5)+scale_colour_manual(values=pal)+scale_shape_manual(values=c(16,17))+
 scale_x_continuous(labels=cf,limits=c(0,NA),expand=expansion(mult=c(.01,.08)))+
 labs(title=title)+theme(plot.title=element_text(size=12),panel.grid.major.y=element_blank())
}
p<-p5(tot,"A    Total document scores")+p5(rate,"B    Mean hits per 1,000 tokens")+plot_layout(guides="collect")+
 plot_annotation(title="Language associated with sentiment and emotion",subtitle="Panel A sums distinct matches per speech. Panel B counts repeated words and gives each speech equal weight.",caption="Civilian group, 12 speeches. Military group, 8 speeches. NRC categories can overlap.",theme=base)
out("05_groups",p & theme(legend.position="top"),11,6.1)
matplot<-function(df,vars,fmt,title,sub,lab,cap=keynote){
 u<-long(df,vars)
 u$key<-factor(u$key,levels=vars)
 u$who<-factor(u$id,levels=rev(ids))
 u$txt<-sprintf(fmt,u$value)
 ggplot(u,aes(key,who,fill=value))+geom_tile(colour="white",linewidth=.3)+
 geom_text(aes(label=txt,colour=value>max(value)*.55),size=3.35,family="Arial",show.legend=FALSE)+scale_colour_manual(values=c(ink,"white"))+
 scale_fill_gradient(low="#F2F8FA",high="#00554F",limits=c(0,max(u$value)))+
 scale_y_discrete(labels=lbl)+scale_x_discrete(position="top",labels=lab)+
 labs(title=title,subtitle=sub,caption=cap)+theme(panel.grid=element_blank(),legend.position="none",axis.text.x=element_text(size=9.6))
}
s<-readtab("sentiment")
out("06_emotions",matplot(s,em,"%.0f","Sentiment and emotion by address","Distinct NRC word matches in each category. A word can contribute to multiple categories.",tools::toTitleCase(em)),12.5,7.7)
out("07_average",dot(s$average,"Average sentiment score by address","Unweighted mean of four dictionary scores. The methods have different scales and longer texts can match more words.",function(v)sprintf("%.2f",v)),10.5,7.7)
out("S1_rates",matplot(readtab("NRC_per1000"),em,"%.1f","Emotion rates by address","NRC matches per 1,000 alphabetic tokens, counting each occurrence.",tools::toTitleCase(em)),12.5,7.7)
dict<-c("nrc","bing","afinn","syuzhet")
ranks<-s
ranks[dict]<-lapply(s[dict],function(a)rank(-a))
out("S2_ranks",matplot(ranks,dict,"%.1f","How the four dictionaries rank each address","1 = most positive score in a column. Ties share the mean rank. Darker cells indicate lower placement.",c("NRC","Bing","AFINN","Syuzhet")),9,7.6)
v<-head(readtab("terms"),17)
out("S3_frequency",ggplot(v,aes(count,reorder(term,count)))+geom_col(fill=teal,width=.65)+geom_text(aes(label=count),hjust=-.25,size=3.8,colour=ink)+scale_x_continuous(expand=expansion(mult=c(0,.1)))+theme(panel.grid.major.y=element_blank())+labs(title="Terms occurring at least 50 times",subtitle="Total occurrences after cleaning and removing stopwords. Each speech contributes its full count."),9,6.4)
g<-readtab("LDA_grid")
peak<-g |> group_by(start) |> slice_max(logLik,n=1,with_ties=FALSE)
g$run<-factor(g$start,levels=1:3,labels=paste("Start",1:3))
peak$run<-factor(peak$start,levels=1:3,labels=paste("Start",1:3))
p8<-ggplot(g,aes(k,logLik,colour=run))+geom_line(linewidth=.7)+geom_point(size=1)+geom_point(data=peak,size=3)+
 scale_colour_manual(values=c(teal,blue,rust))+facet_grid(run~.)+scale_x_continuous(breaks=c(2,10,20,25,30,40,50))+
 geom_text(data=peak,aes(label=paste0("K = ",k)),hjust=-.2,vjust=-.6,size=3.65,fontface="bold")+
 scale_y_continuous(labels=cf,expand=expansion(mult=c(.1,.35)))+
 labs(title="Topic model fit across 49 candidate sizes",subtitle="Training log likelihood by number of topics (K). Larger dots show the highest value in each run.",
      caption="Each start uses a separate seed for each K. The highest training likelihood does not establish predictive accuracy.")+theme(legend.position="none")
out("08_models",p8,10.5,6.6)
topics<-function(pref,id,title){
 mm<-readtab(paste0(pref,"topic_shares"))
 h<-mm |> pivot_longer(-id,names_to="topic",values_to="share")
 h$doc<-factor(h$id,levels=rev(ids))
 n<-ncol(mm)-1
 p<-ggplot(h,aes(topic,doc,fill=share))+geom_tile(colour="white",linewidth=.32)+
  geom_text(data=filter(h,share>=.05),aes(label=sprintf("%.0f",100*share),colour=share>.50),size=3.05,show.legend=FALSE)+
  scale_fill_gradient(low="#EAF2F4",high="#006961",limits=c(0,1))+scale_colour_manual(values=c(ink,"white"))+
  scale_x_discrete(position="top")+scale_y_discrete(labels=lbl)+theme(axis.text.x=element_text(size=9),legend.position="none",panel.grid=element_blank())+
  labs(title=title,subtitle="Rows sum to 100% before rounding. Shares of at least 5% are labelled. Topic numbers apply only to this fit.",caption=keynote)
 out(id,p,if(n>10)12.7 else 9.5,7.7)
}
topics("","09_topics","Estimated topic shares by speech")
topics("K05_","S4_five_topics","What changes with five topics?")
topics("K25_","S5_fixed25","Topic shares at the paper’s fixed 25 topics")
heat<-function(f,id,title,sub,limits,tree=FALSE){
 u<-readtab(f)
 z<-as.matrix(u[,-1]);rownames(z)<-u$id
 stopifnot(identical(colnames(z),ids),identical(rownames(z),ids))
 hc<-hclust(dist(z),method="complete")
 ord<-if(tree)hc$order else seq_along(ids)
 tag<-lbl[ord]
 z<-z[ord,ord]
 diag(z)<-NA
 dy<-expand.grid(y=20:1,x=1:20)
 dy$score<-as.vector(z)
 p<-ggplot(dy,aes(x,y))+geom_tile(aes(fill=score),colour="white",linewidth=.22)+
 scale_fill_gradientn(colours=c("#F0F6F5","#A4DBCC","#379489","#0D4654","#112944"),limits=limits,breaks=seq(0,limits[2],length.out=4),na.value="#D1D8DE",labels=function(x)if(limits[2]<.001)sprintf("%.5f",x) else sprintf("%.2f",x),name="Cosine")+
 scale_x_continuous(breaks=1:20,labels=tag,expand=c(0,0))+
 scale_y_continuous(breaks=1:20,labels=rev(tag),expand=c(0,0))+
 theme(panel.grid=element_blank(),axis.text.x=element_text(angle=58,hjust=1,vjust=1,size=9.6),axis.text.y=element_text(size=10),legend.title=element_text(size=10),legend.position="top",legend.key.width=unit(1.1,"in"))+
 labs(title=title,subtitle=sub,caption="Grey diagonal = self-comparison.  DD = Democracy Day   ·   GG = Governor-General   ·   PM = Prime Minister   ·   R = Resignation.")
 if(tree){
  nodes<-list();edges<-list()
  for(i in 1:19){
   a<-lapply(hc$merge[i,],function(k) if(k<0)c(21-match(-k,ord),21) else nodes[[k]])
   x<-21+i/19*2.6
   mid<-mean(c(a[[1]][1],a[[2]][1]))
   nodes[[i]]<-c(mid,x)
   edges[[i]]<-data.frame(x=c(a[[1]][2],a[[2]][2],x),x2=x,y=c(a[[1]][1],a[[2]][1],a[[1]][1]),y2=c(a[[1]][1],a[[2]][1],a[[2]][1]))
  }
  p<-p+geom_segment(data=bind_rows(edges),aes(x=x,y=y,xend=x2,yend=y2),colour=ink,linewidth=.34)
  write.csv(data.frame(step=1:19,left=hc$merge[,1],right=hc$merge[,2],height=hc$height),paste0("updated/",id,"_tree.csv"),row.names=FALSE)
 }
 out(id,p,11.4,9.3)
}
heat("T7_cosine","10_similarity","Similarity of fitted topic proportions","Off-diagonal values are all below 0.00015. Scale magnified. Tree by merge order.",c(0,.00015),TRUE)
heat("TFIDF_cosine","S6_words","Shared vocabulary after weighting distinctive terms","Cosine of TF–IDF vectors. Speeches are ordered by text year. Darker cells indicate more shared vocabulary.",c(0,.20))
heat("legacy_rank_cosine","S7_legacy","Diagnostic only: similarity of ranked topic IDs","The historical formula uses topic numbers as quantities. Renumbering the topics can change every cell.",c(0,1))
u<-t2
u$y<-20:1
u$tag<-paste0(u$record_year,"    ",u$display)
out("S8_occasions",ggplot(u,aes(y=y))+geom_vline(xintercept=0,colour="#A4BAC3",linewidth=1.1)+
 geom_point(aes(x=0,colour=group,shape=group),size=3.6)+geom_text(aes(x=.04,label=tag),hjust=0,family="Arial",fontface="bold",colour=ink,size=3.7)+
 geom_text(aes(x=.45,label=occasion),hjust=0,colour=ink,family="Arial",size=3.7)+scale_colour_manual(values=pal)+scale_shape_manual(values=c(16,17))+
 scale_x_continuous(limits=c(-.01,1.08))+scale_y_continuous(breaks=1:20)+theme(axis.text=element_blank(),panel.grid.major.x=element_blank())+
 labs(title="Twenty speeches in chronological order",subtitle="Year of the address and occasion. The original filenames remain available in Table 2.",caption="Equal spacing indicates order. The civilian group includes the interim government, Prime Minister and Governor-General."),9.2,8.2)
