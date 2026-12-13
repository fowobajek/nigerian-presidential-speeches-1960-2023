"""Typeset the checked 20-speech release. R computes all estimates. Interpretive text is specific to this release."""
import csv,os
from pathlib import Path
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics as fm
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor as C
from reportlab.lib.utils import ImageReader
from reportlab.lib.pagesizes import A4
from reportlab.lib.utils import simpleSplit
from pypdf import PdfWriter
fonts=Path('/System/Library/Fonts/Supplemental')
if fonts.exists():
 for name,f in zip(('reg','bold','ser'),('Arial','Arial Bold','Georgia')):fm.registerFont(TTFont(name,str(fonts/(f+'.ttf'))))
 R,B,G='reg','bold','ser'
else:R,B,G='Helvetica','Helvetica-Bold','Times-Roman'
def data(f):return list(csv.DictReader(open(f+'.csv',encoding='utf-8')))
def u(f):return data('updated/'+f)
t2=u('T2_speeches')
scores=u('sentiment')
rates=u('NRC_per1000')
def label(r):
 return r['display']+' '+r['record_year']+(' DD' if r['year']=='2019' else '')
names={r['id']:label(r) for r in t2}
assert len(t2)==20 and sum(int(i['words']) for i in t2)==39478 and len(u('T6_topics'))==24
ink='#102D42';teal='#006B61';muted='#465F70';pale='#E9F4F1';lite='#F2F6F8';rust='#A24017'
W,H=A4;M=37;U=W-2*M
c=canvas.Canvas('Nigeria_speeches_report.pdf',pagesize=A4,pageCompression=1)
c.setTitle('Twenty Nigerian addresses, 1960–2023 | Replication and update')
c.setAuthor('Reproducible analysis of the supplied Nigerian speech collection')
n=0;y=0
def txt(x,yy,t,size=10,font=R,color=ink,right=False):
 c.setFont(font,size);c.setFillColor(C(color))
 (c.drawRightString if right else c.drawString)(x,H-yy,str(t))
def rule(yy,col='#BFD0D5'):
 c.setStrokeColor(C(col));c.setLineWidth(.6);c.line(M,H-yy,W-M,H-yy)
def box(x,yy,w,h,col):
 c.setFillColor(C(col));c.rect(x,H-yy-h,w,h,stroke=0,fill=1)
def page(tag,title):
 global n,y
 if n:
  print(n,round(y), 'OVERFLOW' if y>792 else '')
  c.showPage()
 n+=1
 c.bookmarkPage('P%d'%n);c.addOutlineEntry(title,'P%d'%n,0)
 txt(M,32,'NIGERIA    /    SPEECH STUDY                                     1960–2023',8.4,B,teal)
 txt(W-M,32,tag.upper(),8.4,B,muted,True);rule(44)
 rule(803);txt(M,819,'Fowobaje et al. (2022)   /   Replication and update     •     13 December 2026',8,R,muted)
 txt(W-M,819,'%02d'%n,9,B,ink,True)
 sz=24
 while fm.stringWidth(title,G,sz)>U:sz-=.5
 txt(M,82,title,sz,G);y=100
def para(s,size=10.6,color=ink,font=R,gap=10):
 global y
 for ln in simpleSplit(s,font,size,U-2):
  txt(M,y+size,ln,size,font,color);y+=size*1.35
 y+=gap
def h(s):
 global y
 y+=6;txt(M,y+11,s,11.3,B,teal);y+=21
def note(s):para(s,9.2,muted)
def fig(k,w=U):
 global y
 path=next(Path('figures').glob(k+'_*.png'))
 im=ImageReader(str(path));a,b=im.getSize();height=w*b/a
 c.drawImage(im,(W-w)/2,H-y-height,w,height);y+=height+6
def table(header,rows,weights,right=(),size=9.3,pad=4.8):
 global y
 widths=[float(f)*U/sum(weights) for f in weights]
 for i,row in enumerate([header]+rows):
  assert len(row)==len(widths)
  font=B if i==0 else R
  ls=[simpleSplit(str(v),font,size,w-10) or [''] for v,w in zip(row,widths)]
  high=max(map(len,ls))*size*1.18+2*pad
  box(M,y,U,high,ink if not i else lite if i%2 else '#FFFFFF')
  x=M
  for j,(cell,w) in enumerate(zip(ls,widths)):
   for l,v in enumerate(cell):
    if fm.stringWidth(v,font,size)>w-8:print("WIDE",n,v)
    txt(x+(w-5 if j in right else 5),y+pad+size+size*1.18*l,v,size,font,'#FFFFFF' if not i else ink,j in right)
   x+=w
  y+=high
 rule(y);y+=9
def link(title,url):
 global y
 txt(M,y+9,title,9.4,B,teal);c.linkURL(url,(M,H-y-13,W-M,H-y+2),relative=0,thickness=0);y+=17
def f(v):return f'{float(v):,.1f}'
def num(v):return f'{int(v):,}'
page('Findings','Twenty Nigerian addresses, 1960–2023')
para('Civilian addresses were longer on average and contained more positive language per 1,000 tokens. The earlier conclusion that many speeches shared nearly identical topic profiles did not survive a check of the similarity calculation.',13.1,ink,G,15)
for j,(v,t) in enumerate([('20','speeches'),('15','speakers'),('39,478','words'),('12 / 8','civilian / military')]):
 x=M+j*U/4
 box(x,y,U/4-3,56,pale);txt(x+10,y+25,v,17,B,teal);txt(x+10,y+42,t,9.3,R,ink)
y+=68
h('Table 1   /   Length by administration group')
table(['Group','Speeches','Characters','Words','Mean chars.','Mean words'],[[r['group'],r['n'],num(r['characters']),num(r['words_total']),f(r['mean_characters']),f(r['mean_words'])] for r in u('T1_length_by_group')],[85,65,88,77,79,86],range(1,6))
para('Civilian texts averaged 625 more words. The medians were 2,040.5 and 1,235.5 words, respectively. Raw emotion totals therefore reflect differences in both the number and length of texts.')
h('Three results to take forward')
para('Vocabulary. “Government” occurred 218 times in 19 speeches. “Nigeria” and “country” appeared in all 20. The count of 221 for “government” in the earlier study was reproduced on the archived data.')
para('Sentiment. The civilian group averaged 92.3 positive and 31.0 negative matches per 1,000 tokens. The military group averaged 79.4 and 49.0. These dictionary matches describe language. They cannot establish leadership quality or a causal effect of government type.')
para('Topics. The highest training likelihood occurred at 24 topics. Every speech had a different dominant topic. With only 20 texts, the model separates individual documents too sharply to support robust historical groupings.')
h('Scope of the update')
para('The collection spans several kinds of address. It includes a resignation, a transition plan, a later tribunal broadcast and Buhari’s Democracy Day address of 12 June 2019. A narrower 13-speech comparison checks how much those choices matter. Each file contributes separately, including second civilian terms.')
note('The seven numbered tables follow the original study. The companion figure book contains ten redesigned figures and eight supplements. Full precision, alternative models and checks are in the data package.')
page('Corpus and dates','Which speeches entered the analysis?')
para('The table separates the year encoded in each filename from the delivery year of the text. All 20 files were retained. Character counts include spaces and line breaks. DD denotes Democracy Day.')
h('Table 2   /   Texts, occasions and lengths')
table(['File stem','Text year','Occasion','Characters','Words'],[[r['file'][:-4],r['record_year'],r['occasion'],num(r['characters']),num(r['words'])] for r in t2],[104,52,198,66,47],(1,3,4),8.7,4.2)
note('The accompanying CSV also reports the office interval associated with the file label and its elapsed days. Where an address falls outside the labelled office, that interval does not date the speech. No end date is assumed for Tinubu.')
h('Three date discrepancies remain visible')
para('Azikiwe’s file contains part of his 1960 Governor-General address. Gowon discusses the 1967 creation of states. Buhari’s military accession broadcast is dated 1 January 1984. The charts use these delivery years. File stems remain unchanged for traceability.',10)
para('Balewa and Azikiwe are grouped with civilian leaders. Shonekan is included there as interim head. Murtala is classified as military. The narrower comparison excludes these non-presidential civilian occasions, Gowon, Obasanjo 1976, Abdulsalami 1998 and Buhari 2019. It retains Shagari’s inaugural evening broadcast.',10)
page('Historical comparison','What reproduced from the 2022 study?')
para('The archived SpeechesNG.csv contains 18 records. I reran the archived calculation on those records, preserving the original labels and the repeated text. This separates historical reproducibility from the choice of evidence for the update.')
table(['Measure','Published','Archive rerun','20 texts, archive¹','20 texts, cleaned'],[
['Civilian / military','10 / 8','10 / 8','12 / 8','12 / 8'],
['Words','38,699','38,699','39,478','39,478'],
['Characters','238,753','238,753','242,414','242,414'],
['“Government”','221','221','215','218'],
['Distinct terms','4,921','4,922','5,060','4,913'],
['Shared terms','1,889','1,889','2,035','2,060'],
['Full matrix zeros','89%','88.61%','89.25%','89.00%'],
['Shared matrix zeros','73%','79.24%','80.71%','80.68%'],
['Selected topics','25','24','23','24']],[107,68,82,106,108],(1,2,3,4),9.2,5.1)
note('¹ Current decoded texts with the archived cleaning operations. The two updated runs differ in token preparation. Word and character counts precede this step. Topic models have random initializations.')
h('Where the data changed')
para('All 18 published character and word counts matched. Abacha’s archived entry contained the same 5,620-character text three times. Keeping one copy reduced that speech from 2,685 to 895 words. Jonathan’s archived “2010” row was the 2011 inauguration. The 512-word accession address now has its own record. Tinubu adds 1,976 words.')
para('The archived 2003 Obasanjo speech was already in the paper. Its current transcription has one fewer word. The archived and updated totals also differ because older encodings obscured some spaces. Every updated speech uses a single decoded text for all analyses.')
h('Where the calculations differ')
para('The full vocabulary differed from the paper by one term. The shared vocabulary count matched, but the proportion of zero cells differed by 6.24 percentage points. The historical scan used one new start because the original sequence of random seeds was unavailable. The archived 25-topic outputs and new 25-topic estimates are stored separately.')
para('The article reports 12 terms occurring at least 60 times. The rerun also found the singular “nigerian” 65 times. The three reported “government” correlations reproduced to two decimals. The published “economic” associations instead align with “economy”, the word queried by the archived code. Its correlation with “inflation” was 0.81.',10)
page('Repeated terms','How did successive addresses differ?')
para('The same person may appear in several roles. A separate record for every address preserves the distinction between military rule, civilian inauguration, succession and an address marking a new term.')
h('Table 3   /   Speakers with more than one text')
table(['Speaker','Speeches','Mean characters','Mean words'],[[r['speaker'],r['speeches'],f(r['mean_characters']),f(r['mean_words'])] for r in u('T3_repeated_speakers')],[125,75,120,105],(1,2,3))
note('These are speech counts. The Jonathan pair covers succession and a subsequent election. The original paper’s means were calculated for Buhari and Obasanjo alone.')
h('Civilian comparisons, one speech per row')
pairs=['Obasanjo 1999','Obasanjo 2003','Jonathan 2010','Jonathan 2011','Buhari 2015','Buhari 2019','Tinubu 2023']
table(['Address','Words','Mean score','Positive¹','Negative¹','Net¹'],[[names[s['id']],num(s['words']),f"{float(s['average']):.2f}",f(r['positive']),f(r['negative']),f(r['net'])] for s,r in zip(scores,rates) if s['id'] in pairs],[129,55,78,66,66,57],range(1,6),9.6,5.9)
note('¹ Repeated NRC word matches per 1,000 tokens. Net = positive minus negative. The mean score is the unscaled four-dictionary average used in the paper.')
para('Obasanjo’s second civilian inauguration was 1,319 words longer than his first. His net rate rose from 51.8 to 64.0. Buhari’s 2019 address was 1,105 words longer than his 2015 speech, and its net rate rose from 28.1 to 51.2. The two occasions differ because the 2019 address was delivered on Democracy Day.')
para('Jonathan’s 2011 inauguration had a higher four-dictionary average than his short 2010 accession address, yet the net rate was lower. The latter was delivered in mourning. An automated score alone can miss the purpose of the address.')
h('Tinubu’s 2023 inauguration')
para('Tinubu’s address contained 1,976 words. Its four-dictionary mean was 78.33. Its closest lexical match was Jonathan 2011 (TF–IDF cosine 0.134), followed by Obasanjo 2003 (0.132). The narrow gap does not justify a claim of influence.')
page('Vocabulary','Frequent words and their distribution')
para('Two documents can use the same word many times or many documents can use it once. The frequency table and the two companion word clouds distinguish repetition from breadth.')
h('Table 4   /   Cumulative term thresholds')
table(['At least','Terms','Terms newly qualifying at this threshold'],[[r['minimum'],r['n'],', '.join(z['term']+' ('+z['count']+')' for z in u('terms') if int(z['count'])>=int(r['minimum']) and int(z['count'])<top) or 'None'] for r,top in zip(u('T4_thresholds'),[999,221,150,100,80,60])],[60,53,360],(0,1),9.6,4.5)
fig('S3',445)
note('The cleaned document–term matrix contains 16,623 occurrences of 4,913 terms. Requiring presence in at least two documents retains 13,381 occurrences of 2,060 terms. The 100 most frequent terms were all shared, so the second word cloud sizes terms by document count to avoid duplicating the first image.')
page('Associations','Which words vary together?')
para('Table 5 gives the strongest Pearson correlations across the 20 speeches for each term appearing at least 60 times. The calculation uses counts in each speech. A large value does not imply the words were adjacent or even used in the same sentence.')
h('Table 5   /   Up to ten associations with r ≥ 0.65')
assoc=u('T5_associations')
table(['Term','Associated terms and correlations'],[[key,',  '.join(r['term']+' '+format(float(r['r']),'.2f') for r in assoc if r['anchor']==key)] for key in dict.fromkeys(r['anchor'] for r in assoc)],[89,390],(),8.9,5.9)
para('Using counts, “government” tracked “civil” most closely (r = 0.72). With rates per 1,000 words, its closest association was “military” (r = 0.89). Document length affects the ordering. The strongest partner of “economic” in the count analysis, “proper”, appeared in just three speeches.',10.2)
note('Associations use unrounded coefficients for eligibility, then rank by strength and break ties alphabetically. No significance tests or multiplicity claims are attached. The CSV includes the number of speeches containing each associated term.')
page('Sentiment and emotion','The denominator changes the comparison')
fig('05')
e=['positive','negative','trust','anticipation','joy','fear','sadness','anger','surprise','disgust']
tot=u('NRC_totals');means=u('NRC_group_per1000')
table(['NRC category','Civilian total','Military total','Civilian rate','Military rate','Rate gap¹'],[[k.title(),num(tot[0][k]),num(tot[1][k]),f(means[0][k]),f(means[1][k]),f(float(means[0][k])-float(means[1][k]))] for k in e],[107,78,78,78,78,65],range(1,6),9,3.8)
note('¹ Civilian minus military, calculated before rounding. Totals count a matched word once per speech in each category. Rates count every occurrence per 1,000 tokens and average across speeches. These are different measures.')
para('Civilian totals were higher in all ten categories. After counting repeated matches and adjusting for length, the military group had higher rates for anger, disgust, fear, sadness and negative language. Joy was about twice as frequent in civilian texts. The difference in surprise was small.',10.4)
page('Dictionary comparisons','Where do the sentiment methods agree?')
para('The paper’s summary score averages four signed document scores with different scales. Obasanjo 2003 ranked highest and Buhari’s military accession text ranked lowest, as in the original study. The methods do not always agree on the sign.')
table(['Speech','NRC','Bing','AFINN','Syuzhet','Mean','Coverage¹'],[[names[s['id']],s['nrc'],s['bing'],s['afinn'],f"{float(s['syuzhet']):.2f}",f"{float(s['average']):.2f}",f(r['coverage_pct'])+'%'] for s,r in zip(scores,rates)],[138,42,45,56,60,57,76],range(1,7),9.2,4.1)
note('¹ Share of tokens matching at least one NRC category. The average matched share was 14.3% for civilian speeches and 15.5% for military speeches. The group mean of the four-dictionary score was 63.47 and 15.61, respectively.')
para('Across speeches, pairwise Spearman correlations between the four dictionaries ranged from 0.80 to 0.93. For Buhari’s 1984 broadcast, Bing and AFINN gave negative scores, while NRC and Syuzhet gave positive scores. The combined score of −2.54 masks this disagreement.')
note('The package’s polarity function lowercases the NRC entry TRUE while its emotion function leaves the entry uppercase. This accounts for a one-point difference for some documents. The extension lowercases the dictionary consistently.')
page('Sensitivity checks','How robust is the group contrast?')
fig('06')
h('Net positive matches per 1,000 tokens')
sens=data('checks/occasion_sensitivity')
table(['Included addresses','Civilian n','Military n','Civilian','Military','Gap'],[[nm,a['n'],b['n'],f(a['net']),f(b['net']),f(float(a['net'])-float(b['net']))] for nm,a,b in zip(['All supplied speeches','Inaugural or accession subset','Without 2019 Democracy Day'],sens[::2],sens[1::2])],[198,67,65,57,57,43],range(1,6),9,4.4)
para('Removing all speeches by one speaker at a time left a civilian advantage of 25.1 to 35.3 net matches per 1,000 tokens. The surprise contrast changed sign for at least one omission. These ranges describe sensitivity, not confidence intervals.',10.3)
para('NRC assigns “government” to both negative language and fear. Excluding that one word from the fear numerator lowered mean rates from 23.2 to 19.2 for civilian texts and from 38.6 to 28.2 for military texts. That example shows why individual words need context.',10.3)
page('Model selection','How many topics can 20 speeches sustain?')
fig('08')
h('Three independent starting sequences')
stab=data('checks/topic_stability')
table(['Run','Peak K','Log likelihood','Dominant topics','Speeches >95%¹','Largest cosine'],[[r['start'],r['K'],f"{float(r['logLik']):,.2f}",r['dominant_topics'],r['n_above_95'],f"{float(r['largest_pair']):.6f}"] for r in stab],[38,54,93,105,107,92],range(1,6),9.3,4.5)
note('¹ Number of speeches assigning over 95% of their topic weight to a single topic. All three winning fits assigned a different dominant topic to every speech.')
para('The best log likelihood was −78,468.85 at K = 24. The best K = 25 fit was close at −78,474.63. Reusing the unmodified historical cleaner on the 20 texts shifted the overall peak to 23. These small shifts and the one-topic-per-speech pattern argue against a precise substantive topic count.')
para('For comparison, I also fitted a five-topic model using the first run’s seed. Even then 14 texts put over 95% of their weight on one topic. Shagari 1979 and Tinubu 2023 share nearly identical five-topic proportions, although they separate in the 24-topic model. Topic similarity depends heavily on model size.')
note('Each model used an integer matrix of terms present in at least two speeches. Selection follows the article’s in-sample criterion. No predictive validation or inference about the true number of political themes is implied.')
page('Topics','The words defining each fitted topic')
para('Table 6 lists the ten highest-probability words for each of the 24 topics. Mean share gives each speech equal weight. Numeric IDs belong only to this fitted model.',10.3)
h('Table 6   /   Topic words in descending probability order')
table(['ID','Share','Top ten words'],[[r['topic'],('<0.01%' if float(r['mean_share'])<.0001 else f"{100*float(r['mean_share']):.2f}%"),', '.join(r['word'+str(j)] for j in range(1,11))] for r in u('T6_topics')],[33,51,417],(1,),8.4,2.7)
note('Frequent general words recur across topics. For instance, T05 includes “boko” and “haram” alongside “government” and “people”. T15 has very little weight. The CSV supplies the word probabilities and the full set of document shares.')
page('Topic distributions','What did the model separate?')
fig('09')
para('Only Azikiwe’s Governor-General address and Abdulsalami’s transition broadcast assigned 95% or less to their largest topic. For Azikiwe the main topics include references to office, the Commonwealth and colonial government. For Abdulsalami, administration and economic vocabulary overlap with parties and elections.')
h('A lower-dimensional comparison')
table(['K = 5','Mean share','Eight highest-probability words'],[[r['topic'],f"{100*float(r['mean_share']):.1f}%",', '.join(r['word'+str(j)] for j in range(1,9))] for r in u('K05_T6_topics')],[46,75,360],(1,),9.4,4.4)
note('The five-topic fit serves as a sensitivity check. K = 5 topic IDs have no direct relationship to the numbers in Table 6. Figures S4 and S5 show the alternative five-topic and 25-topic fits.')
page('Similarity','Why the original similarities were high')
para('The archived script sorted topics by estimated importance within each speech, then calculated cosines on the numeric topic IDs in that order. The IDs are arbitrary. A topic numbered 20 does not carry twice the weight of topic 10.',11.6)
h('A direct test using the saved original model')
table(['Comparison','Ranked IDs','Topic proportions'],[
['Abacha 1993 and Murtala 1975','0.91005','0.000069'],
['Lowest pair, original 18 texts','0.62462','0.000039'],
['Highest pair, original 18 texts','0.91005','0.000183'],
['Largest change on renumbering, updated model','0.197143','<0.000001']],[245,100,128],(1,2),9.6,6)
para('Using the saved topic order reproduced all 153 off-diagonal entries of the published matrix at five decimal places. Using the saved topic proportions instead gives a maximum below 0.0002. The historical coefficients are reproducible, but their magnitude cannot support a conclusion about shared subject matter.')
para('For the updated fit, I randomly relabelled all topics in the same way across speeches. The largest change in ID-based similarity was 0.197. The corrected calculation was invariant to numerical precision. All 190 pairs and both calculations are available in the package.')
h('Comparing vocabulary directly')
para('Using TF–IDF to give less weight to common words, Abdulsalami 1998 and Obasanjo 1999 had the largest cosine (0.181). Obasanjo’s two civilian inaugurations followed at 0.169. These calculations avoid interpreting topic IDs as weights.')
table(['Two civilian addresses by the same speaker','TF–IDF cosine','24-topic cosine'],[[names[r['first']]+'  /  '+names[r['second']],f"{float(r['cosine']):.3f}",f"{float(next(v['cosine'] for v in u('pairs') if v['first']==r['first'] and v['second']==r['second'])):.6f}"] for r in u('TFIDF_pairs') if r['first'] in pairs and r['second'] in pairs and r['first'].split()[0]==r['second'].split()[0]],[241,110,110],(1,2),9.5,5.4)
note('TF–IDF and topic weights answer different questions. Their absolute magnitudes should not be compared as if measured in the same space. The lexical heatmap is Figure S6. The historical calculation is shown as a diagnostic in Figure S7.')
page('Pairwise results','Topic similarity for every speech pair')
para('Table 7 shows the lower half of the symmetric matrix in millionths. Divide a cell by 1,000,000 to obtain cosine similarity. For example, 138 represents 0.000138. Self-comparisons equal 1 and are omitted.',10.4)
mx=u('T7_cosine')
def code(i):return f'{i+1:02d}'
table(['ID']+[code(i) for i in range(19)],[[code(i)]+[str(round(float(row[ids['id']])*1e6)) if j<i else '' for j,ids in enumerate(t2[:-1])] for i,row in enumerate(mx) if i],[1]*20,range(1,20),7.65,3.5)
h('Key to the matrix')
table(['ID','Address','ID','Address'],[[code(i),label(t2[i]),code(i+10),label(t2[i+10])] for i in range(10)],[32,201,32,201],(),9.2,3.0)
note('The largest off-diagonal value, 0.0001383, joins Shonekan’s resignation and Jonathan’s accession. Even this value is close to zero. The top pair should not be treated as evidence of rhetorical affinity. Full values appear in updated/T7_cosine.csv.')
page('Clustering','Reading the similarity heatmap')
fig('10')
para('The diagonal is hidden because every speech has a cosine of 1 with itself. Displaying those values would obscure the remaining cells. The heatmap uses a much narrower scale to make the tiny differences visible. Even the darkest off-diagonal cell is less than 0.00015.')
para('The tree groups speeches by Euclidean distance between rows of the cosine matrix and uses complete linkage. Horizontal branch positions show merge order. The linkage heights are nearly identical because the diagonal dominates the distance calculation. The unrounded heights are in the tree CSV.')
note('The groupings provide little evidence for distinct rhetorical traditions. The wider range of lexical similarities in Figure S6 gives a more useful description of the words shared by individual addresses.')
page('Methods and provenance','How the analysis was reproduced')
h('Source and comparison')
para('The reference is Fowobaje, Mashood, Ekholuenetale and Ibidoja (2022), SN Social Sciences 2, article 279. The reproduction uses the local archived CSV, R script and saved topic outputs. The update uses all 20 text files in the supplied directory, including the 2019 speech restored from the earlier project. Every address has its own record. The analysis is descriptive.',10.2)
h('Text processing')
para('The updated reader accepts UTF-8 and Windows-1252, standardizes line endings and nonbreaking spaces, and retains paragraph boundaries. Words are whitespace-delimited. For the main matrix, the code separates joined sentence boundaries, numbers and dashes, removes Unicode punctuation, lowercases, removes tidytext stopwords and retains terms of at least three characters. The archived script did not request stemming. A separate matrix check uses stemming and a four-character minimum to examine the prose description.',10.1)
h('Sentiment and modelling')
para('Syuzhet scores raw documents with NRC, Bing, AFINN and Syuzhet. The paper-style mean weights those scores equally. Repeated-token rates split at characters other than English letters and apostrophes, keep all nonempty tokens and lowercase the NRC entries. Category labels may overlap. The script runs variational EM with topicmodels for K = 2 through 50, keeps the maximum training likelihood and also stores the best K = 25 model. The recorded seeds permit a separate rerun.',10.1)
h('Limits of interpretation')
para('The archive mixes speaking occasions and political offices. The 13-text check is an operational classification, not a certificate of transcript completeness. Government group, historical era, speaker, occasion and document length vary together. Repeated speakers are dependent. Lexicons miss negation, context and rhetorical purpose. No population estimates, causal claims or tests of leadership quality follow from these scores.',10.1)
h('Linked records and primary texts')
link('Original article  /  SN Social Sciences, 2022','https://link.springer.com/article/10.1007/s43545-022-00570-x')
link('Full-text record, tables and figures  /  PubMed Central','https://pmc.ncbi.nlm.nih.gov/articles/PMC9753883/')
link('Office periods  /  State House, Abuja','https://statehouse.gov.ng/past-heads-of-state-and-presidents/')
link('Azikiwe, 1960  /  Library of Congress','https://tile.loc.gov/storage-services/service/amed/amedscd/2008700237/2008700237.pdf')
link('Historical broadcasts  /  Nigeria’s Great Speeches in History','https://nairametrics.com/wp-content/uploads/2012/10/Nigeria-great-speeches.pdf')
link('Obasanjo, 2003  /  Dawodu archive','https://www.dawodu.com/obas13.htm')
link('Jonathan, 2010  /  Electoral Repository of Nigeria','https://electoralrepository.electoralhub.org/wp-content/uploads/2025/06/GEJ-INAUGURAL-SPEECH-2010.pdf')
link('Buhari, 2019  /  Federal Ministry of Information and National Orientation','https://fmino.gov.ng/address-by-h-e-president-muhammadu-buhari-at-the-2019-national-democracy-day-at-the-eagle-square-abuja-12th-june-2019/')
link('Tinubu, 2023  /  State House, Abuja','https://statehouse.gov.ng/first-inaugural-address-by-president-bola-ahmed-tinubu-delivered-on-may-29-2023-at-the-eagle-square-abuja/')
print(n,round(y),'OVERFLOW' if y>792 else '')
c.save()
writer=PdfWriter()
for p in sorted(Path('figures').glob('*.pdf')):
 writer.append(str(p),outline_item=p.stem.replace('_',' '))
assert len(writer.pages)==18
writer.write('Nigeria_speeches_figures.pdf')
