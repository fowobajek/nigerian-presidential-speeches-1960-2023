"""Read-only checks on the numerical release. Run at repository root."""
import csv, itertools
from pathlib import Path
import numpy as np
from scipy.stats import spearmanr
def tab(name):
    with open(name+'.csv',encoding='utf8') as f:return list(csv.DictReader(f))
def read(name):return tab('extension/'+name)
def col(rows,name):return np.array([float(r[name]) for r in rows])
def near(a,b):np.testing.assert_allclose(a,b,rtol=0,atol=1e-8)
d=tab('updated/analysis_dataset')
keys=[r['id'] for r in d]
src=read('sources')
for rows in [src,read('segmentation'),read('negation')]:
    assert keys==[r['id'] for r in rows]
assert all(a['record_year']==b['date_or_month'][:4] and a['core']==b['core'] for a,b in zip(d,src))
assert sum(r['core']=='yes' for r in src)==13
assert col(d,'words').sum()==39478 and col(d,'tokens').sum()==39616
assert col(read('segmentation'),'segments').sum()==1846 and col(read('segmentation'),'split_segments').sum()==0
g=np.array([r['group']=='Civilian' for r in d])
y=col(d,'record_year')
for method in ['raw','scope1','scope3','scope5']:
    n=read('negation')
    z=1000*col(n,method)/col(n,'n')
    near(z,col(n,method+'_rate'))
    if method=='raw':near(z,col(d,'rate_net'))
    t=next(r for r in read('group_gaps') if r['sample']=='All' and r['measure']==method)
    near(z[g].mean()-z[~g].mean(),float(t['gap']))
    for sub,ix in [('All',y>0),('Pre1999',y<1999),('From1999',y>=1999)]:
        row=next(r for r in read('time') if r['sample']==sub and r['measure']==method)
        near(spearmanr(y[ix],z[ix]).statistic,float(row['year_rho']))
prs=read('pairs')
assert len(prs)==190 and {(r['first'],r['second']) for r in prs}==set(itertools.combinations(keys,2))
for kind in ['equal','weighted','trimmed']:
    vectors={r['id']:np.array(list(r.values())[1:],float) for r in read('vectors_'+kind)}
    near([np.dot(vectors[r['first']],vectors[r['second']]) for r in prs],col(prs,kind))
for r in read('similarity'):
    near(spearmanr(col(prs,'equal'),col(prs,r['method'])).statistic,float(r['rho_equal']))
assert len(read('within'))==7 and len(read('audit_key'))==100
a=tab('checks/archive_similarity')
assert len(a)==153 and np.max(np.abs(col(a,'archive')-col(a,'recovered')))<.00000501
s=read('permutations')
assert len(s)==1000 and max(col(s,'max_weight_change'))<1e-12
near(np.median(col(s,'max_id_change')),0.19140271493212657)
for row in read('topic_diagnostics'):
    runs=[r for r in read('topic_runs') if r['k']==row['k']]
    pairs=[r for r in read('topic_matched') if r['k']==row['k']]
    topics=[r for r in read('topic_bytopic') if r['k']==row['k']]
    assert len(runs)==10 and len(pairs)==45 and len(topics)==10*int(row['k'])
    near(col(topics,'npmi').mean(),float(row['mean_npmi']))
    near(col(pairs,'mean_jaccard').mean(),float(row['mean_jaccard']))
    near(np.median(col(runs,'dominant')),float(row['median_dominant']))
print('Verified occasion register, token counts, group and time estimates, 190 speech pairs, 153 historical pairs, 1000 permutations and topic summaries.')
