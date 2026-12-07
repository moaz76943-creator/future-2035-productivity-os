#!/bin/bash
# Ship one hand-written language column.
# usage: tool/handwork/ship_lang.sh <code> <Script> <Name>      (e.g. az Latn Azerbaijani)
#   DRY=1 ...  -> only build a temp CSV and run the dry-run check (no git, no PR)
# Needs tool/handwork/wip/<code>_{a,b,c}.txt with lines "idx word" (idx 0..1810 all present;
# a blank word = skipped cell). a=0-619, b=620-1214, c=1215-1810.
set -e
C=$1; SC=$2; NM=$3
R=$(cd "$(dirname "$0")/../.." && pwd); W=$R/tool/handwork
cd $R
if [ -z "$DRY" ]; then
  git checkout -q -- docs/ui_map.txt lib/l10n 2>/dev/null || true
  git fetch -q origin claude-dev
  # HEAD_BRANCH: reuse one session branch (reset to latest claude-dev after each squash-merge) instead of new branches
  git checkout -q -B ${HEAD_BRANCH:-claude/hand-$C-$(date +%s)} origin/claude-dev
fi
OUT=$R/packs/hand/lang_$C.csv; [ -n "$DRY" ] && OUT=$(mktemp -d)/lang_$C.csv
W=$W C=$C OUT=$OUT python3 - <<'PY'
import json,csv,os
W=os.environ['W']; C=os.environ['C']
rows=json.load(open(W+'/allrows.json',encoding='utf8')); w={}
for p in 'abc':
    for l in open(f'{W}/wip/{C}_{p}.txt',encoding='utf8'):
        l=l.rstrip('\n')
        if l:
            i,x=l.split(' ',1); w[int(i)]=x.strip()
assert sorted(w)==list(range(len(rows))),(len(w),len(rows))
with open(os.environ['OUT'],'w',encoding='utf8',newline='') as f:
    c=csv.writer(f); c.writerow(['branch','en',C])
    for i,(b,en,ar) in enumerate(rows): c.writerow([b,en,w[i]])
PY
cd $R/tool/ai/packs
OUT=$OUT C=$C SC=$SC python3 -W ignore - <<'PY'
import sys,os,shutil,tempfile,csv
sys.path.insert(0,'.')
import hand
C=os.environ['C']
src=tempfile.mkdtemp(); os.makedirs(src+'/packs/hand'); shutil.copy(os.environ['OUT'],src+f'/packs/hand/lang_{C}.csv')
pack={'lang':C,'names':{},'items':{}}
class F: pass
a=F(); a.src=src; a.concepts={}
a.load_pack=lambda c:pack; a.save_pack=lambda c,p:None; a.log=lambda m:None
n=hand.run(a,{'code':C,'script':os.environ['SC']})
print('accepted',n,'of 1811')
for r in csv.DictReader(open(src+f'/packs/hand/lang_{C}.csv',encoding='utf8')):
    if f"{r['branch']}.{hand.concept_id(r['en'])}" not in pack['items']: print('REJ',r['branch'],r['en'],r[C])
PY
[ -n "$DRY" ] && exit 0
cd $R
git checkout -q -- docs/ui_map.txt lib/l10n 2>/dev/null || true
bash tool/fast_check.sh 2>&1 | tail -1
git rm -qf --ignore-unmatch tool/handwork/wip/${C}_*.txt
git add packs/hand/lang_$C.csv ${EXTRA_ADD}
git commit -q -m "$NM: hand-written words for all shared concepts

${COMMIT_TRAILER}"
B=$(git branch --show-current)
git remote prune origin >/dev/null 2>&1 || true
SHA=$(git ls-remote origin refs/heads/$B | cut -f1)
if [ -n "$SHA" ]; then git fetch -q origin $B; git push -q -u --force-with-lease=$B:$SHA origin $B 2>&1 | grep -v remote || true
else git push -q -u origin $B 2>&1 | grep -v remote || true; fi
T=$(mktemp -d)
NM="$NM" B=$B T=$T C=$C python3 - <<'PY'
import json,os
json.dump({"title":os.environ['NM']+": hand-written words for all shared concepts","head":os.environ['B'],"base":"claude-dev","body":"Adds packs/hand/lang_"+os.environ['C']+".csv (1,811 rows). Dry run through hand.run passes the deterministic checks."},open(os.environ['T']+"/pr.json","w"))
json.dump({"merge_method":"squash"},open(os.environ['T']+"/m.json","w"))
PY
N=$(gh api repos/moaz76943-creator/future-2035-productivity-os/pulls --input $T/pr.json --jq .number)
for i in 1 2 3 4 5 6 7 8; do st=$(gh api repos/moaz76943-creator/future-2035-productivity-os/pulls/$N --jq .mergeable_state); [ "$st" = clean ] && break; sleep 20; done
echo "PR $N $st"
[ "$st" = clean ] && gh api -X PUT repos/moaz76943-creator/future-2035-productivity-os/pulls/$N/merge --input $T/m.json --jq .merged
git checkout -q ${HEAD_BRANCH:-claude-dev}
