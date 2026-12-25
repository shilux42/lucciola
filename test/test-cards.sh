#!/usr/bin/env bash
# Opens, closes and turns off in a real browser without a window. Needs Chromium: set CHROMIUM, or the test is skipped.
cd "$(dirname "$0")/.." || exit 1
browser=${CHROMIUM:-$(command -v chromium || ls ~/.cache/ms-playwright/chromium_headless_shell-*/*/chrome-headless-shell 2>/dev/null | tail -1)}
[ -x "$browser" ] || { echo "skipped: no Chromium"; exit 0; }
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT; cp ./*.{html,css,js} "$work"
python3 - "$work/index.html" <<'P'
import sys
p=sys.argv[1]; t=open(p).read()
probe='''<script>(async()=>{const out=[],ok=(name,v)=>out.push((v?'ok ':'FAIL ')+name),wait=ms=>new Promise(r=>setTimeout(r,ms)),wins=()=>document.querySelectorAll('.win').length;
await wait(300);ok('off: only the study card',wins()===0&&!!document.querySelector('#cards .card'));
lightUp();ok('the first card is the hub, at once',active===hub&&wins()===1);
show(WHO[1]);show(WHO[2]);ok('two more cards',wins()===3&&row.length===2);
const f=WHO[2].f;shut(WHO[2]);ok('a closed card is still seen dropping',f.isConnected&&f.classList.contains('filed'));ok('the next one is in use',active===WHO[1]);
show(WHO[2]);ok('reopened while the old one drops',WHO[2].f!==f&&active===WHO[2]);await wait(400);ok('the old one is gone',!f.isConnected&&wins()===3);
WHO.forEach(show);turnOff();await wait(0);ok('off at once for the key',document.title.endsWith('(off)')&&!active);await wait(700);ok('all back within 0.7 seconds',wins()===0);
lightUp();ok('turns on again from the hub',active===hub&&wins()===1);
document.body.innerHTML='<pre>'+out.join('\\n')+'</pre>'})()</script>'''
open(p,'w').write(t.replace('</body>',probe+'</body>'))
P
timeout 40 "$browser" --headless --user-data-dir="$work/p" --allow-file-access-from-files --window-size=1920,1080 --virtual-time-budget=6000 --dump-dom "file://$work/index.html" 2>/dev/null | grep -oE "(ok|FAIL) [^<]*" > "$work/out"
cat "$work/out"; n=$(grep -c ^ok "$work/out"); echo "$n passed"; [ "$n" = 10 ]
