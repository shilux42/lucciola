#!/bin/bash
# Tests of "open.sh --toggle" and "--show" with a pretend niri: the keyboard goes to the desk and comes back. Needs jq.
cd "$(dirname "$0")/.." || exit 1
D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; export XDG_RUNTIME_DIR=$D PATH=$D/bin:$PATH F=$D; mkdir "$D/bin"
cat > "$D/bin/niri" <<'N'
#!/bin/bash
case "$*" in
*outputs) echo '{"A":{"name":"HDMI-A-1","logical":{}},"B":{"name":"eDP-1","logical":{}}}';;
*focused-window) echo "{\"id\":$(cat $F/focus)}";;
*workspaces) echo "[{\"output\":\"HDMI-A-1\",\"is_active\":true,\"active_window_id\":$(cat $F/top)},{\"output\":\"eDP-1\",\"is_active\":true,\"active_window_id\":1}]";;
*" windows") echo '[{"id":1,"app_id":"term"},{"id":5,"app_id":"doc"},{"id":9,"app_id":"lucciola","title":"lucciola'"$(cat $F/state)"'"}]';;
*focus-window-previous) echo 1 > $F/focus;;
*focus-window*) w=${*: -1}; echo $w > $F/focus; [ $w = 1 ] || echo $w > $F/top;;
esac
N
chmod +x "$D/bin/niri"; n=0; ok(){ if [ "$2" = "$3" ]; then n=$((n+1)); echo "ok      $1"; else echo "FAILED  $1: got [$2], expected [$3]"; exit 1; fi; }
now(){ echo "$(cat $D/focus) $(cat $D/top)"; }
echo > $D/state; truncate -s0 $D/state; echo 1 > $D/focus; echo 5 > $D/top
./open.sh --toggle; ok "the desk comes to the front, over the document" "$(now)" "9 9"
./open.sh --toggle; ok "the document and the keyboard go back" "$(now)" "1 5"
echo 9 > $D/top; ./open.sh --toggle; ./open.sh --toggle; ok "nothing was covered: only the keyboard goes back" "$(now)" "1 9"
echo 9 > $D/focus; ./open.sh --toggle; ok "nothing remembered: back to the previous window" "$(now)" "1 9"
rm -f $D/lucciola/key.js; echo " (off)" > $D/state; echo 5 > $D/top; echo 1 > $D/focus; ./open.sh --toggle; ok "off: the first press only brings it to the front" "$(now) $(ls $D/lucciola/key.js 2>/dev/null)" "9 9 "
./open.sh --toggle; ok "off: the second press turns it on and stays" "$(now) $(grep -c KEY $D/lucciola/key.js)" "9 9 1"
truncate -s0 $D/state; ./open.sh --toggle; ok "on: the next press gives everything back" "$(now)" "1 5"
ok "and tells the page to turn off" "$(grep -c ",1)" $D/lucciola/key.js)" "1"
echo 5 > $D/top; echo 1 > $D/focus; ./open.sh --show; ok "show: the desk is in front, the keyboard stays" "$(now)" "1 9"
./open.sh --show; ok "show again: nothing changes" "$(now)" "1 9"
./open.sh --toggle; ./open.sh --toggle; ok "after show, the key gives back the document" "$(now)" "1 5"
echo 5 > $D/focus; ./open.sh --show; ok "show while you work on that screen: it does not cover it" "$(now)" "5 5"
echo "$n passed"
