"""Generate speech vectors locally. The first argument is the private working folder."""
import csv, sys, hashlib
from pathlib import Path
import numpy as np
from tokenizers import Tokenizer
import onnxruntime as ort
ort.disable_telemetry_events()
w=Path(sys.argv[1])
for name,sha in [('model.onnx','6fd5d72fe4589f189f8ebc006442dbb529bb7ce38f8082112682524616046452'),('tokenizer.json','be50c3628f2bf5bb5e3a7f17b1f74611b2561a3a27eeab05e5aa30f411572037')]:
    assert hashlib.sha256((w/name).read_bytes()).hexdigest()==sha
tok=Tokenizer.from_file(str(w/'tokenizer.json'))
tok.no_padding()
tok.no_truncation()
model=ort.InferenceSession(str(w/'model.onnx'),providers=['CPUExecutionProvider'])
def norm(a):
    return a/np.linalg.norm(a,axis=-1,keepdims=True)
s=list(csv.DictReader((w/'sentences.csv').open(encoding='utf8')))
ids=[r['id'] for r in csv.DictReader(open('updated/analysis_dataset.csv',encoding='utf8'))]
lengths=[]; chunks=[]
for i,row in enumerate(s):
    pieces=tok.encode(row['text'],add_special_tokens=False).ids
    lengths.append(len(pieces))
    for j in range(0,len(pieces),254):
        chunks.append((i,[tok.token_to_id('[CLS]')]+pieces[j:j+254]+[tok.token_to_id('[SEP]')]))
chunks.sort(key=lambda t:len(t[1]))
sums=np.zeros((len(s),384))
for start in range(0,len(chunks),32):
    batch=chunks[start:start+32]
    a=np.zeros((len(batch),len(batch[-1][1])),dtype=np.int64)
    for j,(_,t) in enumerate(batch): a[j,:len(t)]=t
    mask=(a!=0).astype(np.int64)
    h=model.run(None,dict(input_ids=a,attention_mask=mask,token_type_ids=np.zeros_like(a)))[0]
    v=norm((h*mask[:,:,None]).sum(1))
    for j,(i,t) in enumerate(batch): sums[i]+=v[j]*(len(t)-2)
vectors=norm(sums)
assert np.isfinite(vectors).all()
def save(name,rows):
    with open('extension/'+name+'.csv','w',newline='') as f: csv.writer(f).writerows(rows)
audit=[['id','segments','wordpieces','split_segments','short_segments']]
for name in ['equal','weighted','trimmed']:
    rows=[['id']+['v%d'%n for n in range(1,385)]]
    for key in ids:
        ix=[i for i,r in enumerate(s) if r['id']==key]
        l=np.array(lengths)[ix]
        if name=='equal':audit.append([key,len(ix),sum(l),sum(l>254),sum(l<6)])
        weights={'equal':np.ones_like(l),'weighted':l,'trimmed':(l>=6).astype(int)}[name]
        rows.append([key]+norm(np.average(vectors[ix],axis=0,weights=weights)).tolist())
    save('vectors_'+name,rows)
save('segmentation',audit)
print(len(s),len(chunks),len(ids))
