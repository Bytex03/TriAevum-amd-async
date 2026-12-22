import struct,collections,json,re,glob,pickle
B='/mnt/d/Port MM3d amd/'; T='/mnt/d/Moonfall_Curse-v0.5.0-alpha.1-Windows-x64/traza.txt'
E=struct.Struct('<IIQQQIIQQ')
D=open(B+'prueba/forge/shader-corpus/portable.o3ps','rb').read(); n=struct.unpack_from('<8s4I',D)[3]
def sig(w):
    dec={};var=[];i=5
    while i<len(w):
        c=w[i]>>16;o=w[i]&0xffff
        if o==71 and w[i+2] in(30,33,34): dec.setdefault(w[i+1],{})[w[i+2]]=w[i+3]
        elif o==59: var.append((w[i+2],w[i+3]))
        elif o==54: break
        i+=c
    r=lambda sc,k:tuple(sorted(dec[v][k] for v,s in var if s==sc and k in dec.get(v,{})))
    return (r(3,30),r(1,30),tuple(sorted((dec[v].get(34,0),dec[v][33]) for v,s in var if s in(0,2,12) and 33 in dec.get(v,{}))))
S={}
for i in range(n):
    e=E.unpack_from(D,24+i*E.size)
    if e[0]==3: S[e[2]]=(e[3],e[4],sig(struct.unpack_from('<%dI'%e[5],D,e[7])),e[5])
pickle.dump(S,open('/root/work/firmas.pkl','wb'))
R=json.load(open(B+'prueba/forge/shader-corpus/pipelines-0.json'))['pipelines']; used={int(x['nri_fragment_source']['source_id'],16) for x in R}
req={};pi=[]
for l in open(T,errors='replace'):
    if 'PICA_PIPELINE_REQUEST' in l:
        d=dict(re.findall(r'(\w+)=(\w+)',l)); req.setdefault((d['vs'],d['fs']),(int(d['nri_source'],16),d['applied']))
    elif 'NRI_PIPELINE_CREATE' in l:
        d=dict(re.findall(r'(\w+)=([\w.]+)',l)); k=(d['vs'],d['fs'])
        if k in req: pi.append((req[k],l.split(' topo=')[1].strip(),float(d['ms'])))
new=[p for p in pi if int(p[0][1],16)>>18]
print('applied en traza:',collections.Counter(p[0][1] for p in new))
G=collections.defaultdict(set)
for (s,a),st,ms in new:
    if s in S: G[S[s][2]].add(a)
orph={k for k in S if k not in used}
print('huerfanos',len(orph)); cnt=collections.Counter(S[k][2] for k in orph)
for g,a in G.items(): print(a,'huerfanos con la misma firma:',cnt[g],'| salidas',g[0],'entradas',g[1],'recursos',len(g[2]))
print('huerfanos en total que encajan:',sum(cnt[g] for g in G))
print('otras firmas:',[(c,g[0],len(g[2])) for g,c in cnt.most_common(14) if g not in G])
def split(st): i=st.index(' b0='); return st[:i],st[i:]
for f,name in((lambda s:split(s)[0],'estado'),(lambda s:split(s)[1],'vertices'),(lambda s:s,'ambos')):
    c=collections.Counter(f(p[1]) for p in new); tot=sum(c.values()); acc=0; o=[]
    for i,(k,v) in enumerate(c.most_common(),1):
        acc+=v
        if i in(1,2,3,5,8,12,20,30): o.append('%d:%d%%'%(i,100*acc/tot))
    print(name,'distintos',len(c),'acumulado',o)
