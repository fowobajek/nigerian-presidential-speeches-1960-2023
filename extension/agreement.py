"""Compare two independently completed human coding forms, without publishing any text."""
import csv, sys
import numpy as np
from pathlib import Path
def read(p):
    with open(p,encoding='utf-8-sig') as f: rows=list(csv.DictReader(f))
    out={r['code']:r for r in rows}
    assert len(out)==len(rows)==100
    return out
key=read('extension/audit_key.csv')
def ratings(path):
    z=read(path)
    assert z.keys()==key.keys()
    a=np.array([int(z[i]['rating']) for i in key])
    assert np.isin(a,[-1,0,1]).all()
    return a
def compare(name,a,b):
    mat=np.zeros((3,3),int)
    np.add.at(mat,(a+1,b+1),1)
    po=np.mean(a==b)
    pe=mat.sum(0)@mat.sum(1)/len(a)**2
    print(name, 'agreement', po,'kappa', (po-pe)/(1-pe) if pe<1 else 'undefined', 'rows=first, columns=second, order -1,0,1',mat,sep='\n')
def versus(name,a):
    for k in ['raw','scope3']:
        compare(name+' vs '+k,a,np.sign([int(row[k]) for row in key.values()]))
if __name__=='__main__':
    if len(sys.argv)!=3: raise SystemExit('Supply two completed CSV files')
    a,b=map(ratings,sys.argv[1:])
    compare('Reader A vs B',a,b)
    versus('A',a)
    versus('B',b)
