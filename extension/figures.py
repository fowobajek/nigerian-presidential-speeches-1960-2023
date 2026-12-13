"""Public figures from the derived results. Run at repository root."""
import csv
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
def data(path):return list(csv.DictReader(open(path+'.csv',encoding='utf8')))
def col(data,key):return np.array([float(r[key]) for r in data])
def save(fig,name):
    for fmt in ('png','pdf'):
        fig.savefig('extension/'+name+'.'+fmt,dpi=330,bbox_inches='tight',pad_inches=.08,facecolor='white')
    plt.close(fig)
ink='#183047';green='#00685E';red='#A84116';soft='#D9E2E7'
plt.rcParams.update({'font.size':10,'font.family':'DejaVu Sans','axes.spines.right':False,'axes.spines.left':False,'axes.spines.top':False,'axes.edgecolor':soft,'axes.labelcolor':ink,'text.color':ink,'xtick.color':ink,'ytick.color':ink,'ytick.major.size':0,'axes.axisbelow':True,'pdf.fonttype':42})
q=data('checks/archive_similarity')
fig,axes=plt.subplots(1,2,figsize=(8,3.05),layout='constrained')
for ax,key,title,color in zip(axes,['recovered','probability_cosine'],['A   Ranked topic numbers','B   Topic proportions'],[red,green]):
    x=col(q,key)
    if key=='probability_cosine':x*=1e6
    ax.grid(axis='y',color=soft,lw=.6)
    ax.hist(x,bins=np.linspace(.60,.94,18) if key=='recovered' else np.arange(20,201,10),color=color,edgecolor='white',linewidth=.6)
    ax.set_title(title,loc='left',size=11,weight='bold',color=ink)
    ax.set_ylabel('Speech pairs')
    ax.set_xlabel('Cosine' if key=='recovered' else 'Cosine × 1,000,000')
    if key=='recovered':
        ax.axvline(78/102,color=ink,ls='--',lw=1.5)
        ax.set_xticks([.6,.7,.8,.9])
        ax.text(.95,.94,'Random order\nmean 0.765',ha='right',va='top',transform=ax.transAxes,fontsize=8.5)
save(fig,'F1_archive')
d=data('updated/analysis_dataset')
fig,ax=plt.subplots(figsize=(8,4.0),layout='constrained')
ax.grid(axis='y',color=soft,lw=.7)
ax.axvline(1999,c=ink,ls=':',lw=1.1)
ax.axhline(0,color=ink,lw=.7)
ax.set_xticks([1960,1970,1980,1990,1999,2010,2023])
ax.set_xlim(1956,2027);ax.set_ylim(-9,111)
ax.set_ylabel('Net matches per 1,000 tokens')
ax.set_xlabel('Delivery year')
items=[('Civilian','o',green),('Military','^',red)]
for r in d:
    _,marker,c=items[int(r['group']=='Military')]
    x=int(r['record_year']); y=float(r['rate_net'])
    ax.scatter(x,y,marker=marker,s=62,facecolor=c if r['core']=='yes' else 'white',edgecolor=c,lw=1.5,zorder=3)
    labels={'Jonathan 2010':(-6,1,'right'),'Tinubu 2023':(-6,5,'right'),'Buhari 2015':(0,-15,'center'),'Buhari 2019':(-6,-4,'right'),'Shonekan 1993':(-7,9,'right'),'Gowon 1966':(5,2,'left')}
    if r['id'] in labels:
        a,b,h=labels[r['id']]
        ax.annotate(r['id'] if r['id']!='Gowon 1966' else 'Gowon 1967',(x,y),xytext=(a,b),textcoords='offset points',ha=h,fontsize=8.6)
ax.legend(handles=[Line2D([],[],marker=m,ls='',color=c,label=label,ms=7) for label,m,c in items]+[Line2D([],[],marker='o',ls='',color=ink,mfc='white',label='Outside 13-speech subset',ms=7)],loc='upper left',ncol=3,fontsize=8.6,frameon=False,bbox_to_anchor=(0,1.14))
save(fig,'F2_time')
p=data('extension/pairs')
fig,ax=plt.subplots(figsize=(8,3.9),layout='constrained')
ax.grid(color=soft,lw=.6)
ax.scatter(col(p,'tfidf'),col(p,'equal'),s=18,alpha=.72,color=green,lw=0)
ax.set_xlabel('TF–IDF cosine');ax.set_ylabel('Sentence embedding cosine')
ax.set_xlim(0,.202);ax.set_ylim(.39,1.015)
for a,b,tag,dx,dy in [('Jonathan 2011','Tinubu 2023','Jonathan 2011 and Tinubu 2023',.005,.972),('Abdulsalam 1998','Obasanjo 1999','Abdulsalami 1998 and Obasanjo 1999',.086,.52),('Obasanjo 1999','Obasanjo 2003','Obasanjo 1999 and 2003',.132,.975)]:
    z=next(r for r in p if r['first']==a and r['second']==b)
    xy=(float(z['tfidf']),float(z['equal']))
    ax.scatter(*xy,s=38,marker='D',color=red,zorder=5)
    ax.annotate(tag,xy=xy,xytext=(dx,dy),fontsize=8.4,arrowprops=dict(arrowstyle='-',color=ink,lw=.75),bbox=dict(facecolor='white',edgecolor='none',pad=.3))
save(fig,'F3_similarity')
