"""Generate negation diagnostics and two private, blinded coding forms."""
from pathlib import Path
import csv,sys,re,random,hashlib
w=Path(sys.argv[1])
def read(p): return list(csv.DictReader(open(p,encoding='utf8')))
def save(p,rows):
    with open(p,'w',encoding='utf8',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=rows[0]);writer.writeheader();writer.writerows(rows)
lex={r['word']:int(r['positive'])-int(r['negative']) for r in read(w/'dictionary.csv')}
neg=set("no not never neither nor without cannot hardly scarcely nobody nothing nowhere".split())
ss=read(w/'sentences.csv')
for r in ss:
    tokens=re.findall("[a-z']+|[,.:;!?]",r['text'].lower())
    prev=[]; raw=0; delta={1:0,3:0,5:0}; flips=0; n=0
    for t in tokens:
        if t in ',.:;!?' or t in ('but','yet','however'):
            prev=[]
            if len(t)>1:n+=1
            continue
        n+=1
        val=lex.get(t,0)
        raw+=val
        for width in delta:
            if val and sum(prev[-width:])%2:
                delta[width]-=2*val
                if width==3:flips+=1
        prev.append(t in neg or t.endswith("n't"))
    r.update(n=n,raw=raw,flips=flips,**{'scope'+str(k):raw+v for k,v in delta.items()})
summary=[];sample=[];rng=random.Random(22023)
for d in read('updated/analysis_dataset.csv'):
    rows=[r for r in ss if r['id']==d['id']]
    z={key:sum(r[key] for r in rows) for key in ['n','raw','flips','scope1','scope3','scope5']}
    assert z['n']==int(d['tokens']) and abs(1000*z['raw']/z['n']-float(d['rate_net']))<1e-8,d['id']
    summary.append(dict(id=d['id'],**z,**{k+'_rate':1000*z[k]/z['n'] for k in ['raw','scope1','scope3','scope5']}))
    pool=[r for r in rows if 6<=r['n']<=45]
    for group in ('positive','negative','scope','zero','any'):
        choices=[r for r in pool if {'positive':r['raw']>0,'negative':r['raw']<0,'scope':r['flips']>0,'zero':r['raw']==0,'any':True}[group]]
        take=rng.choice(choices or pool)
        pool.remove(take)
        sample.append(dict(take,stratum=group if choices else 'fallback'))
rng.shuffle(sample)
blind=[];lookup=[]
for i,r in enumerate(sample):
    code='A%03d'%(i+1)
    blind.append(dict(code=code,segment=r['text'],rating='',reason=''))
    lookup.append(dict(code=code,**{k:r[k] for k in ['id','sentence','stratum','raw','scope3','flips']},sha256=hashlib.sha256(r['text'].encode()).hexdigest()))
save('extension/negation.csv',summary)
save('extension/audit_key.csv',lookup)
for person in ['A','B']:
    p=w/('reviewer_'+person+'.csv')
    if not p.exists():save(p,blind)
