#!/bin/bash
# Notepad tests, in temporary folders; the last one uses a headless Firefox with its own profile.
cd "$(dirname "$0")/.." || exit 1
D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; export NOTEPAD_INBOX=$D/inbox NOTEPAD_HOME=$D/home; mkdir "$NOTEPAD_INBOX"
n=0; ok(){ if [ "$2" = "$3" ]; then n=$((n+1)); echo "ok      $1"; else echo "FAILED  $1: got [$2], expected [$3]"; exit 1; fi; }
N=./notepad.py; sheet(){ printf '{"at":%s,"text":"%s","seen":%s}' "$2" "$3" "$4" > "$NOTEPAD_INBOX/$1"; }
ok "empty sheet" "$($N take)" "Notepad: nothing new."
sheet notepad.json 1000 'milk\nbread' 0; sheet 'notepad(1).json' 2000 'milk\nbread\neggs' 0; echo '{"a' > "$NOTEPAD_INBOX/notepad(2).json"
ok "the newest sheet wins" "$($N peek | tr '\n' ' ')" "- milk - bread - eggs "
ok "a half-written file is left alone" "$(ls "$NOTEPAD_INBOX")" "notepad(2).json"
rm "$NOTEPAD_INBOX"/*
ok "take gets every line" "$($N take | wc -l)" 3
ok "nothing is taken twice" "$($N take)" "Notepad: nothing new."
sheet notepad.json 3000 'milk\nbrown bread\neggs' 0
ok "a corrected line is new again" "$($N peek)" "- brown bread"
sheet notepad.json 4000 'milk' 1
ok "the same line written again later counts" "$($N peek)" "- milk"
sheet notepad.json "$(date +%s)000" 'still typ' 1; $N take >/dev/null; ok "nothing is taken while typing" $? 3
sheet notepad.json 10 'old' 1; ok "an old sheet does not replace a new one" "$($N peek)" "- still typ"
ok "only the user can read it" "$(stat -c %a "$NOTEPAD_HOME" "$NOTEPAD_HOME/sheet.json" | tr '\n' ' ')" "700 600 "
# The real page: it loads the sheet, removes what was taken and saves on its own.
rm -f "$NOTEPAD_INBOX"/*; cp *.html *.css *.js "$D"; mkdir "$D/profile"
sed -n '/^user_pref/p' open.sh | sed "s#\$inbox#$NOTEPAD_INBOX#" > "$D/profile/user.js"
cat > "$D/data.js" <<'J'
DATA({at:Date.now()/1000,who:{},note:{at:5,text:'keep me\ntaken',seen:0,taken:[{n:1,at:1,lines:['taken']}]}});
if(!window.once){window.once=1;setTimeout(()=>{NOTE.sheet.value+='\njust written';NOTE.sheet.dispatchEvent(new Event('input'))},1500)}
J
firefox --headless --no-remote --profile "$D/profile" "file://$D/index.html" >/dev/null 2>&1 & f=$!
for _ in $(seq 60); do grep -qs "just written" "$NOTEPAD_INBOX"/*.json && break; sleep .5; done; sleep 1; kill $f; wait $f 2>/dev/null
rm -rf "$NOTEPAD_HOME"; ok "the page saves on its own and removes what was taken" "$($N peek | tr '\n' ' ')" "- keep me - just written "
echo "$n passed"
