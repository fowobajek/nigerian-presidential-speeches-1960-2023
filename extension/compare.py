"""Recompute the extension from public files. Run from repository root."""
import csv,itertools
import numpy as np
from scipy.stats import rankdata
from pathlib import Path
out=Path('extension')
def read(p):
    with open(str(p)+'.csv',encoding='utf-8-sig') as f:return list(csv.DictReader(f))
def array(p):
    with open(str(p)+'.csv',encoding='utf8') as f:
        rows=list(csv.reader(f))[1:]
    return np.array([row[1:] for row in rows],float)
def write(name,rows):
    with (out/(name+'.csv')).open('w',newline='',encoding='utf8') as f:
        w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
def norm(x):return x/np.linalg.norm(x,axis=1,keepdims=True)
def cos(x):
    z=norm(x)
    return z@z.T
def rho(a,b):return np.corrcoef(rankdata(a),rankdata(b))[0,1]
d=read('updated/analysis_dataset')
keys=[r['id'] for r in d]
g=np.array([r['group'] for r in d]);sp=np.array([r['speaker'] for r in d])
yr=np.array([int(r['record_year']) for r in d]);core=np.array([r['core']=='yes' for r in d])
words=np.array([int(r['words']) for r in d])
n=read(out/'negation')
assert [r['id'] for r in n]==keys
v={c:np.array([float(r[c+'_rate']) for r in n]) for c in ('raw','scope1','scope3','scope5')}
assert np.allclose(v['raw'],[float(r['rate_net']) for r in d])
same=g=='Civilian'; everyone=yr>0
subsets={'All':everyone,'Core':core,'Pre1999':yr<1999,'From1999':yr>=1999,'Civilian':same,'Military':~same,
         'Civilian_pre1999':same&(yr<1999),'From1999_core':core&(yr>=1999),'No2019':yr!=2019}
summaries=[]
for sub,m in subsets.items():
    for method,val in {**v,'words':words}.items():
        drop=[rho(yr[ix],val[ix]) for u in set(sp[m]) if (ix:=m&(sp!=u)).sum()>=3 and len(set(yr[ix]))>1]
        summaries.append(dict(sample=sub,measure=method,n=m.sum(),speakers=len(set(sp[m])),mean=val[m].mean(),median=np.median(val[m]),year_rho=rho(yr[m],val[m]),drop_min=min(drop),drop_max=max(drop)))
write('time',summaries)
sens=[]
for name,m in subsets.items():
    if not (any(m&same) and any(m&~same)):continue
    for method,val in v.items():
        def gap(ix):return val[ix&same].mean()-val[ix&~same].mean()
        drop=[gap(m&(sp!=u)) for u in sorted(set(sp[m]))]
        sens.append(dict(sample=name,measure=method,civilian=val[m&same].mean(),military=val[m&~same].mean(),gap=gap(m),drop_min=min(drop),drop_max=max(drop)))
write('group_gaps',sens)
M={}
for variant in ['equal','weighted','trimmed']:
    f=out/('vectors_'+variant)
    assert [r['id'] for r in read(f)]==keys
    x=array(f)
    assert x.shape==(20,384) and np.allclose(np.linalg.norm(x,axis=1),1)
    M[variant]=cos(x)
    if variant=='equal': M['centered']=cos(x-x.mean(0))
for name,p in [('tfidf','TFIDF_cosine'),('lda24','T7_cosine'),('lda5','K05_T7_cosine')]:
    assert [r['id'] for r in read('updated/'+p)]==keys
    M[name]=array('updated/'+p)
idx=np.triu_indices(20,1)
a={k:z[idx] for k,z in M.items()}
ranks={k:rankdata(-z,method='average') for k,z in a.items()}
rows=[];within=[]
for t,(i,j) in enumerate(zip(*idx)):
    r=dict(first=keys[i],second=keys[j],year_gap=yr[j]-yr[i],same_speaker=int(sp[i]==sp[j]),
           **{k:z[t] for k,z in a.items()},**{k+'_rank':z[t] for k,z in ranks.items()})
    rows.append(r)
    if sp[i]==sp[j]:
        within.append(dict(first=keys[i],second=keys[j],both_civilian=int(same[i] and same[j]),words_change=words[j]-words[i],net_first=v['raw'][i],net_second=v['raw'][j],net_change=v['raw'][j]-v['raw'][i],scope3_change=v['scope3'][j]-v['scope3'][i],semantic=r['equal'],lexical=r['tfidf'],semantic_rank=r['equal_rank']))
assert len(rows)==190 and len(within)==7
write('pairs',sorted(rows,key=lambda r:-r['equal']));write('within',within)
stats=[]
for name,z in a.items():
    drop=[]
    for person in sorted(set(sp)):
        keep=(sp[idx[0]]!=person)&(sp[idx[1]]!=person)
        drop.append(rho(z[keep],a['equal'][keep]))
    stats.append(dict(method=name,minimum=z.min(),median=np.median(z),maximum=z.max(),rho_equal=rho(z,a['equal']),rho_lexical=rho(z,a['tfidf']),top10_overlap=sum((ranks[name]<=10)&(ranks['equal']<=10)),drop_min=min(drop),drop_max=max(drop)))
write('similarity',stats)
# Relabel the same 25 topics for all 18 documents. The saved ID matrix has topics down the rows.
ids=array('inputs/LDAGibbsTopicNumberDocuments').T.astype(int)
shares=array('inputs/LDAGibbsTopicProbabilities')
assert np.all(np.sort(ids,axis=1)==np.arange(1,26)) and np.allclose(shares.sum(1),1)
base=cos(ids);corrected=cos(shares);tri=np.triu_indices(18,1)
assert np.allclose(base,array('replication/T7_saved_rank_cosine'))
assert np.allclose(corrected,array('replication/archived_weight_cosine'))
rng=np.random.default_rng(20231213)
diag=[]
for iteration in range(1000):
    p=rng.permutation(25)
    dx=cos(p[ids-1]+1)[tri]
    rev=cos(shares[:,p.argsort()])[tri]
    diag.append(dict(iteration=iteration+1,max_id_change=max(abs(base[tri]-dx)),rho_ids=rho(base[tri],dx),max_weight_change=max(abs(corrected[tri]-rev))))
write('permutations',diag)
assert max(r['max_weight_change'] for r in diag)<1e-12
print('Historical median max change, median rho, max numeric error, original method agreement')
print(np.median([r['max_id_change'] for r in diag]),np.median([r['rho_ids'] for r in diag]),max(r['max_weight_change'] for r in diag),rho(base[tri],corrected[tri]))
