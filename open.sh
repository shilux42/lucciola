#!/bin/bash
# Opens the desk full screen with niri and Firefox, without taking the keyboard. With no variables set you get the demo, with made-up data.
#   LUCCIOLA_SCREEN  where to open it, e.g. HDMI-A-1 (default: an external screen, if there is one)
#   LUCCIOLA_NAME    name of the window and of its folder in memory (default: lucciola)
#   LUCCIOLA_MINE    folder with your own config.js and cards.js
#   LUCCIOLA_DATA    program that writes the real data: it gets "--follow <path of data.js>" and must stop when the window closes
#   open.sh --toggle  brings the desk to the front with the keyboard, opening it if needed; again: if it is off it turns on, if it is on it turns off and what was there before comes back
#   open.sh --show    brings the desk to the front without the keyboard, opening it if needed. If it is already in front, or you are working on that screen, nothing happens
# Firefox runs with a separate profile, in memory: your everyday one is not touched.
here=$(dirname "$(readlink -f "$0")"); name=${LUCCIOLA_NAME:-lucciola}
screens=$(niri msg --json outputs | jq -r '[.[]|select(.logical)|.name]|sort_by(startswith("eDP"))[]'); screen=${LUCCIOLA_SCREEN:-$(head -1 <<<"$screens")}
grep -qxF -- "$screen" <<<"$screens" || { echo "Screen $screen is not connected"; exit 1; }
id() { niri msg --json windows | jq -r --arg n "$name" '[.[]|select(.app_id==$n)][0].id // empty'; }
home=${XDG_RUNTIME_DIR:?}/$name
in_front() { niri msg --json workspaces | jq -r --arg s "$screen" '.[]|select(.output==$s and .is_active).active_window_id // empty'; }
if [ "$1" = --show ]; then
  mkdir -p -m 700 "$home"; exec 9>"$home/toggle.lock"; flock -n 9 || exit 0
  w=$(id); top=$(in_front); [ -n "$w" ] && [ "$top" = "$w" ] && exit 0
  focused=$(niri msg --json focused-window | jq -r '.id // empty'); [ -n "$focused" ] && [ "$focused" = "$top" ] && exit 0
  from=$(niri msg --json workspaces | jq -r '.[]|select(.is_focused).output // empty')
  printf '%s\n' "$top" "$focused" > "$home/before"      # so the key can give everything back
  [ -n "$w" ] || { "$(readlink -f "$0")" 9>&- || exit 1; w=$(id); }
  niri msg action focus-window --id "$w"
  if [ -n "$focused" ]; then niri msg action focus-window --id "$focused"; elif [ -n "$from" ]; then niri msg action focus-monitor "$from"; fi
  exit 0
fi
if [ "$1" = --toggle ]; then
  mkdir -p -m 700 "$home"; exec 9>"$home/toggle.lock"; flock -n 9 || exit 0      # a second press while it is still opening
  focused=$(niri msg --json focused-window | jq -r '.id // empty'); w=$(id)
  off=$(niri msg --json windows | jq -r --arg n "$name" '[.[]|select(.app_id==$n)][0].title // ""|contains("(off)")')
  if [ -n "$w" ] && [ "$focused" = "$w" ] && [ "$off" = true ]; then echo "KEY($(date +%s%3N))" > "$home/key.js"; exit 0; fi
  if [ -n "$w" ] && [ "$focused" = "$w" ]; then      # off again, then back what the desk was covering, then the keyboard where it was
    echo "KEY($(date +%s%3N),1)" > "$home/key.js"
    [ -n "$(head -1 "$home/before" 2>/dev/null)" ] && sleep .8      # something will cover the desk: let the cards go back in the drawer first
    [ -s "$home/before" ] || niri msg action focus-window-previous
    [ -f "$home/before" ] && while read -r old; do [ -n "$old" ] && niri msg action focus-window --id "$old" 2>/dev/null; done < "$home/before"
    rm -f "$home/before"; exit 0
  fi
  covered=$(in_front); [ -n "$w" ] && [ "$covered" = "$w" ] && covered=$(head -1 "$home/before" 2>/dev/null)      # already in front: remember what it covered then
  printf '%s\n' "${covered#"$w"}" "$focused" > "$home/before"
  [ -n "$w" ] || { "$(readlink -f "$0")" 9>&- || exit 1; w=$(id); }
  niri msg action focus-window --id "$w"; exit 0
fi
[ -n "$(id)" ] && { echo "already open"; exit 0; }
profile=$home/firefox; inbox=$home/inbox
mkdir -p -m 700 "$home" "$profile" "$profile/chrome" "$inbox"      # the page drops the notepad into "inbox"
cp "$here"/*.{html,css,js} "$home/"; : > "$home/key.js"
[ -n "$LUCCIOLA_MINE" ] && cp "$LUCCIOLA_MINE"/{config,cards}.js "$home/"
[ -n "$LUCCIOLA_DATA" ] && rm -f "$home/data.js"                    # never made-up data next to the real one
cat > "$profile/user.js" <<P
user_pref("dom.allow_scripts_to_close_windows", true);
user_pref("browser.aboutwelcome.enabled", false);
user_pref("browser.preonboarding.enabled", false);
user_pref("termsofuse.bypassNotification", true);
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("toolkit.telemetry.reportingpolicy.firstRun", false);
user_pref("datareporting.policy.dataSubmissionEnabled", false);
user_pref("browser.shell.checkDefaultBrowser", false);
user_pref("browser.sessionstore.resume_from_crash", false);
user_pref("browser.download.folderList", 2);
user_pref("browser.download.dir", "$inbox");
user_pref("browser.download.useDownloadDir", true);
user_pref("browser.download.alwaysOpenPanel", false);
user_pref("browser.download.manager.addToRecentDocs", false);
user_pref("browser.download.panel.shown", true);
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
P
echo "#downloadsPanel,#downloads-notification-anchor{display:none!important}" > "$profile/chrome/userChrome.css"   # no popup at every save
before=$(niri msg --json focused-window | jq -r '.id // empty')
setsid -f firefox --no-remote --profile "$profile" --name "$name" --class "$name" --kiosk "file://$home/index.html" >/dev/null 2>&1
for _ in $(seq 60); do w=$(id); [ -n "$w" ] && break; sleep .25; done
[ -n "$w" ] || { echo "The window did not show up"; exit 1; }
niri msg action move-window-to-monitor --id "$w" "$screen"
[ -n "$before" ] && niri msg action focus-window --id "$before"
[ -n "$LUCCIOLA_DATA" ] && setsid -f "$LUCCIOLA_DATA" --follow "$home/data.js" >/dev/null 2>&1
echo "open: window $w on $screen"
