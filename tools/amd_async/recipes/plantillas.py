import json,re,glob,collections,pickle
B='/mnt/d/Port MM3d amd/'; T='/mnt/d/Moonfall_Curse-v0.5.0-alpha.1-Windows-x64/traza.txt'
S=pickle.load(open('/root/work/firmas.pkl','rb'))
def leer(t):
    req={};out=[]
    for l in open(t,errors='replace'):
        if 'PICA_PIPELINE_REQUEST' in l:
            d=dict(re.findall(r'(\w+)=(\w+)',l)); req.setdefault((d['vs'],d['fs']),(int(d['nri_source'],16),int(d['applied'],16)))
        elif 'NRI_PIPELINE_CREATE' in l:
            d=dict(re.findall(r'(\w+)=([\w.]+)',l)); k=(d['vs'],d['fs'])
            if k in req: out.append((*req[k],l.split(' topo=')[1].strip(),float(d['ms'])))
    return [o for o in out if o[1]>>18]
def layout(st): return st[st.index(' b0='):]
def st0(st): return st[:st.index(' b0=')]
tpl={}  # texto de estado de la traza -> receta plantilla
uso=collections.Counter()
for g in sorted(glob.glob(B+'work/grabaciones/*')):
    tr=leer(g+'/traza.txt'); P=collections.defaultdict(list)
    for x in json.load(open(g+'/session-pipelines.json'))['pipelines']:
        if x['applied_instrumentation_features']>>18: P[int(x['nri_fragment_source']['source_id'],16)].append(x)
    by=collections.defaultdict(list)
    for s,a,st,ms in tr: by[s].append(st)
    for s,sts in by.items():
        for st in sts: uso[(S[s][2],st)]+=1
        if len(sts)==1==len(P[s]): tpl.setdefault((S[s][2][0],sts[0]),P[s][0])
    print(g.split('/')[-1],'creadas',len(tr),'recetas nuevas',sum(map(len,P.values())))
real=leer(T); print('estados+vertices con plantilla:',len(tpl),'| en tu traza',len({(S[s][2][0],st) for s,a,st,ms in real if s in S}), 'de ellos con plantilla',len({(S[s][2][0],st) for s,a,st,ms in real if s in S}&set(tpl)))
tot=sum(r[3] for r in real)
for k in(1,2,3,4,6,8,99):
    ex=ap=0;n=0
    for s,a,st,ms in real:
        if s not in S: continue
        sig=S[s][2]
        c=collections.Counter()
        for (g,x),v in uso.items():
            if (g[0],x) in tpl: c[x]+= v*(100 if g==sig else 1) if g[0]==sig[0] else 0
        top=[x for x,_ in c.most_common(k) if _]
        if st in top: ex+=ms;n+=1
        elif top: ap+=max(0,ms-155)
    print('estados por shader',k,'| exactas',n,'de',len(real),'| ahorro %.1f s exacto + %.1f s parcial de %.1f'%(ex/1e3,ap/1e3,tot/1e3))
