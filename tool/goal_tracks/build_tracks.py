# -*- coding: utf-8 -*-
"""تركيب مسارات الهدف من المحتوى الموجود (قراءة فقط) + قياس تغطية.
لا يعدّل أي مصدر. المرجع يدخل فقط إذا وُجد محتواه فعلياً في لغة الهدف.
الوسم: يدوي من blueprint (أقسام/فروع/مواضيع) + آلي بكلمات مفتاحية على جمل en
غير المطالب بها (نفس sentence_id عبر اللغات) وكلمات world.common_02.
"""
import json, os, glob, re, sys, collections
sys.path.insert(0, os.path.dirname(__file__))
from blueprint import TRACKS, LEGAL, EDITORIAL
OPS=os.environ.get("DF_OPS", os.path.expanduser("~/workspace/ops"))
OUT=os.environ.get("DF_TRACKS_OUT", f"{OPS}/df_addons/goal_tracks/data")
def jl(p): return [json.loads(l) for l in open(p,encoding='utf-8') if l.strip()]
conv_inv={r['scenario_id']:r for r in jl(f"{OPS}/df_sections/conversations/inventory.jsonl")}
coll_inv=jl(f"{OPS}/df_sections/collocations/inventory.jsonl")
concepts=jl(f"{OPS}/df_words/master/concepts.jsonl")
sent_en={}
for f in sorted(glob.glob(f"{OPS}/df_sentences/batches/en/*.jsonl")):
    for r in jl(f): sent_en[r['sentence_id']]=r
# حوارات محظورة من المسارات بقرار يدوي: ادخار/فوائد، وكل ما يمس الربا
CONV_BAN={"D0175","D0177","D0162","D0163","D0164","D0170","D0171","D0172","D0173","D0174","D0179",
"D0156"}  # D0156: تأمين سيارة مستأجرة في لغات عدة — معلّق DECISIONS_2026-12-18 بند5، استبعاد احتياطي من المسار فقط لا حسم
COLL_BAN={"C0257","C0554","C0555"}  # تأمين سفر/أقساط — القرار المعلّق نفسه؛ يُرفع الاستبعاد إن أبقاها الحسم
# قاعدة الحجب الموثقة في BUILDER_HOLD_FIX.md. الكلمات وحدها كانت تُفلتر
# (status=='present')، فمحجوب في المحادثات أو التراكيب أو الجمل كان يدخل
# المسار مرجعاً متدلياً؛ التركيب الروسي C0907 بحالة unknown نجا لأن قسمه
# غير مطالب به في blueprint، أي بالحظ لا بالحارس (2026-12-19).
_NOT_HOLD_KEYS={"review_status","tts_status","name_status","stroke_status","stroke_order_status"}
def held_status(obj):
    if not isinstance(obj,dict): return None
    for k,v in obj.items():
        if not isinstance(v,str): continue
        if k=="status" or (k.endswith("_status") and k not in _NOT_HOLD_KEYS):
            if v.startswith(("blocked","hold_")) or v in ("hold","unknown","missing"): return v
        elif k in ("review_pass1","review_pass2") and v in ("rejected","held","pending"):
            return f"review_{v}"
    return None

def filled_ids(sec,lang,key):
    ids=set(); files=[]
    for f in sorted(glob.glob(f"{OPS}/df_sections/{sec}/filled/*.jsonl")):
        b=os.path.basename(f)
        # تطابق لغة دقيق: en_ لا يلتقط en_CA_
        if not re.match(rf"^{re.escape(lang)}_(batch1_)?[DC]\d", b): continue  # es_batch1_D0001.. موجود فعلياً
        files.append(b)
        for r in jl(f):
            if not held_status(r): ids.add(r.get(key) or r.get('id'))
    # en/ar المبكرة في expansion/en_ar_*.jsonl بحقل lang صريح (مفحوص 2026-12-18)
    for f in sorted(glob.glob(f"{OPS}/df_sections/{sec}/expansion/*.jsonl")):
        rows=[r for r in jl(f) if r.get('lang')==lang]
        if rows:
            files.append("expansion/"+os.path.basename(f))
            for r in rows:
                if not held_status(r): ids.add(r.get(key) or r.get('id'))
    return ids,files

def build(lang):
    conv_have,cf=filled_ids("conversations",lang,"dialogue_id")
    coll_have,kf=filled_ids("collocations",lang,"collocation_id")
    words_have={r['id'] for r in jl(f"{OPS}/df_words/master/values/{lang}.jsonl") if r.get('status')=='present'}
    sent_have=set()
    for f in sorted(glob.glob(f"{OPS}/df_sentences/batches/{lang}/*.jsonl")):
        for r in jl(f):
            if not held_status(r): sent_have.add(r['sentence_id'])
    tracks=[]; report={}
    for tid,t in TRACKS.items():
        claimed={k:set() for k in ('conv','words','sent','coll')}
        editorial={}
        for m in t['modules']:
            ed=EDITORIAL.get(m['id'],{}); refs=[]
            for sid in ed.get('sent',[]):
                if sid in sent_have and sid not in claimed['sent']:
                    claimed['sent'].add(sid); refs.append({"kind":"sent","id":sid,"tag_source":"manual_editorial"})
            for wid in ed.get('words',[]):
                if wid in words_have and wid not in claimed['words']:
                    claimed['words'].add(wid); refs.append({"kind":"words","id":wid,"tag_source":"manual_editorial"})
            editorial[m['id']]=refs
        modules=[]
        for m in t['modules']:
            refs=[]
            def add(kind,rid,src):
                if rid in claimed[kind]: return
                claimed[kind].add(rid); refs.append({"kind":kind,"id":rid,"tag_source":src})
            for d in m['conv']:
                if d in conv_have and d not in CONV_BAN: add('conv',d,'manual')
            for c in concepts:
                if c['branch'] in m['words'] and c['id'] in words_have: add('words',c['id'],'manual_branch')
            for sid,r in sent_en.items():
                if r['topic'] in m['sentences'] and sid in sent_have: add('sent',sid,'manual_topic')
            for c in coll_inv:
                if (c['section_main'],c['section_sub']) in [tuple(x) for x in m['colloc']] and c['collocation_id'] in coll_have and c['collocation_id'] not in COLL_BAN:
                    add('coll',c['collocation_id'],'manual_section')
            # آلي: كلمات مفتاحية — جمل (كلمتان فأكثر أو كلمة طويلة مميزة) وكلمات common_02
            kw=[re.compile(rf"\b{re.escape(k)}\w*\b",re.I) for k in m['kw']]
            auto_s=[]
            for sid,r in sent_en.items():
                if sid in claimed['sent'] or sid not in sent_have: continue
                hits=sum(1 for p in kw if p.search(r['text']))
                if hits>=2: auto_s.append((hits,sid))
            for hits,sid in sorted(auto_s,reverse=True)[:40]: add('sent',sid,f'auto_kw{hits}')
            kwset={k.lower() for k in m['kw']}
            for c in concepts:
                if c['branch']=='world.common_02' and c['id'] in words_have and c['en'].lower() in kwset:
                    add('words',c['id'],'auto_kw')
            refs=editorial[m['id']]+refs
            modules.append({"module_id":m['id'],"title_ar":m['title_ar'],"title_en":m['title_en'],
                            "cefr":m['cefr'],"refs":sorted(refs,key=lambda x:(x['kind'],x['id']))})
        counts=collections.Counter(r['kind'] for mo in modules for r in mo['refs'])
        auto=sum(1 for mo in modules for r in mo['refs'] if r['tag_source'].startswith('auto'))
        tracks.append({"track_id":tid,"lang":lang,"title_ar":t['title_ar'],"title_en":t['title_en'],
                       "modules":modules,"ref_counts":dict(counts),"auto_tagged":auto})
        report[tid]={"refs":dict(counts),"auto":auto,
                     "per_module":{mo['module_id']:dict(collections.Counter(r['kind'] for r in mo['refs'])) for mo in modules},
                     "legal":LEGAL[tid]}
    return tracks,{"lang":lang,"sources":{"conv_files":cf,"coll_files":kf,"conv_have":len(conv_have),
                   "coll_have":len(coll_have),"words_present":len(words_have),"sent_have":len(sent_have)},"tracks":report}

if __name__=='__main__':
    # بلا حارس كان --help أو dee لغةً: مجموعات have فارغة، فيُكتب
    # tracks_--help.json وتُدمج في coverage.json لغةً (صنف مفتاح
    # --help نفسه في DICTATION_DRIFT_CLOSE). الدالة المشتركة في
    # common.py لا نسخة ثانية، وقبل makedirs وأي كتابة، والقائم
    # في المجلد يُفحص أيضاً فالدمج يمدّد الميت إن سكتنا عنه.
    sys.path.insert(0,f"{OPS}/df_addons/final_generation/tools")
    from common import refuse_unknown_langs
    _langs=refuse_unknown_langs(sys.argv[1:] or ['en','ru'])
    if os.path.isdir(OUT):
        _dead=sorted({f[7:-5] for f in os.listdir(OUT) if f.startswith('tracks_') and f.endswith('.json')})
        if _dead: refuse_unknown_langs(_dead,'existing tracks_*.json')
        _cp=f"{OUT}/coverage.json"
        if os.path.exists(_cp): refuse_unknown_langs(list(json.load(open(_cp,encoding='utf-8'))),'existing coverage.json')
    os.makedirs(OUT,exist_ok=True); allrep={}
    for lang in _langs:
        tracks,rep=build(lang); allrep[lang]=rep
        with open(f"{OUT}/tracks_{lang}.json",'w',encoding='utf-8') as f:
            json.dump(tracks,f,ensure_ascii=False,indent=1)
        print(lang,rep['sources']['conv_have'],rep['sources']['coll_have'],rep['sources']['words_present'],rep['sources']['sent_have'])
        for tid,r in rep['tracks'].items():
            print(" ",tid,r['refs'],"auto",r['auto'])
            for mid,c in r['per_module'].items(): print("   ",mid,c)
    # تشغيل لغات بعينها كان يدهس تغطية البقية كلها، فإصلاح لغة واحدة
    # كان يمحو قياس ثمانين. التغطية تُدمج: المسمّاة تُحدَّث وغيرها تبقى.
    cov_path=f"{OUT}/coverage.json"
    cov=json.load(open(cov_path,encoding='utf-8')) if os.path.exists(cov_path) else {}
    cov.update(allrep)
    json.dump(cov,open(cov_path,'w',encoding='utf-8'),ensure_ascii=False,indent=1)
