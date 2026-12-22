# Reconstruye las recetas perdidas: shaders del paquete sin receta x estados vistos en tus grabaciones.
# uso: recetas_gen.py SALIDA estados_por_shader [muestra]
import json,re,glob,collections,pickle,sys,copy,random,struct
exec(open('/mnt/d/Port MM3d amd/work/scripts/plantillas.py').read().split("real=leer(T)")[0])
real=leer(T); out,k=sys.argv[1],int(sys.argv[2]); muestra=int(sys.argv[3]) if len(sys.argv)>3 else 0
M=(1<<64)-1
def sid(x):
    h=1469598103934665603
    def v(n,b):
        nonlocal h
        for i in range(b): h=((h^((int(n)>>(8*i))&255))*1099511628211)&M
    s=lambda q:(v(int(q['source_id'],16),8),v(int(q['secondary_hash'],16),8),v(q['source_size'],8))
    v(2,4);v(SCH,4);v(x['domain'],1);v(int(x['vertex_shader_key'],16),8);v(int(x['fragment_shader_key'],16),8);s(x['vertex_source']);s(x['fragment_source'])
    v(x['nri_fragment_available'],1)
    if x['nri_fragment_available']: s(x['nri_fragment_source'])
    v(x['requested_instrumentation_features'],4);v(x['applied_instrumentation_features'],4);v(x['attachment_requirements_key'],W['att']);v(x['sample_count'],1);v(x['writes_reactive_mask'],1)
    if x['outline_occlusion_only']: v(1,1)
    v(x['topology'],1);v(x['cull_mode'],1);v(x['framebuffer_flipped'],1)
    v(len(x['vertex_bindings']),4)
    for b in x['vertex_bindings']: v(b['binding'],W['vb'][0]);v(b['byte_stride'],W['vb'][1]);v(b['per_instance'],1)
    v(len(x['vertex_attributes']),4)
    for a in x['vertex_attributes']: v(a['location'],W['va'][0]);v(a['binding'],W['va'][1]);v(a['format'],1);v(a['component_count'],W['va'][2]);v(a['byte_offset'],W['va'][3])
    v(x['color_write_mask'],1);v(x['fragment_operation_mode'],W['fom']);v(x['logic_operation'],1); b=x['blend']
    for n in('enabled','equation_rgb','equation_alpha','source_rgb','dest_rgb','source_alpha','dest_alpha'): v(b[n],1)
    for n in('alpha_test_enabled','depth_test_enabled','depth_write_enabled','depth_compare'): v(x[n],1)
    for n in('enabled','compare','reference','compare_mask','write_mask','fail','depth_fail','pass'): v(x['stencil'][n],1)
    o=x['shader_outputs']
    for n in('scene_domain_blended_overlay','scene_domain_normal_overlay','scene_domain_ambient_overlay'): v(o[n],1)
    if o['scene_domain_transparent_depth_overlay']: v(1,1)
    v(o['writes_ambient_guide'],1)
    for n in('writes_fog_guide','writes_outline_geometry_guide','writes_face_normal_guide','writes_diffuse_albedo_guide','scene_domain_albedo_overlay'):
        if o[n]: v(1,1)
    return '0x%016x'%h
SCH=3
import itertools
R=json.load(open(B+'prueba/forge/shader-corpus/pipelines-0.json'))['pipelines']
for att,vb0,vb1,va0,va1,va2,va3,fom in itertools.product((1,4),(4,1),(4,2),(4,1),(4,1),(1,4),(4,2),(1,4)):
    W=dict(att=att,vb=(vb0,vb1),va=(va0,va1,va2,va3),fom=fom)
    if sid(R[0])==R[0]['pipeline_id']: break
else: raise SystemExit('no se reproduce el identificador')
assert all(sid(x)==x['pipeline_id'] for x in R[::20]); print('identificador reproducido',W)
used={int(x['nri_fragment_source']['source_id'],16) for x in R}
firmas={S[s][2] for s,*_ in real if s in S}|{g for g,_ in uso}
DR=pickle.load(open('/root/work/profundidad.pkl','rb'))  # forma con profundidad propia: casi no se usa
cand=sorted(s for s in S if s not in used and S[s][2] in firmas and not DR[s])
for s,a,st,ms in real:
    if s in S and (S[s][2][0],st) in tpl: uso[(S[s][2],st)]+=1
if muestra: random.seed(7); cand=random.sample(cand,muestra)
rank=[dict() for _ in range(k)]
for s in cand:
    sig=S[s][2]; c=collections.Counter()
    for (g,x),n in uso.items():
        if g[0]==sig[0] and (g[0],x) in tpl: c[x]+=n*(100 if g==sig else 1)
    src={'source_id':'0x%016x'%s,'secondary_hash':'0x%016x'%S[s][0],'source_size':S[s][1]}
    for i,(x,_) in enumerate(c.most_common(k)):
        r=copy.deepcopy(tpl[(sig[0],x)]); r['fragment_source']=r['nri_fragment_source']=src; r['fragment_shader_key']=src['source_id']; r['canonical_pipeline_ids']=[src['source_id']]; r['observation_count']=1; r['pipeline_id']=sid(r); rank[i][r['pipeline_id']]=r
for i,d in enumerate(rank):
    p=[d[q] for q in sorted(d)]; json.dump({'descriptor_schema_version':SCH,'format':'oot3d_pica_pipeline_manifest_v2','pipeline_count':len(p),'schema_version':2,'pipelines':p},open('%s-%d.json'%(out,i+1),'w')); print('lote',i+1,len(p))
