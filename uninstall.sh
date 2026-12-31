#!/usr/bin/env bash
# Takes the desktop themes off and removes them: your old desktop comes back, every file of ours goes. Backups of your settings stay in one folder.
# Only touches your home folder. Run it from inside the Plasma session.
main() {
set -u
lang() {      # the language of the messages, by the rules of POSIX, gettext and KDE; everything unknown is English. The same rules as language() in tools/hfk-plasma
  local l=${LC_ALL:-${LC_MESSAGES:-${LANG:-}}} list=${LANGUAGE:-} f=$HOME/.config/plasma-localerc x
  if [ -z "$l" ] && [ -f "$f" ]; then      # a bare console: what System Settings has written down
    l=$(sed -n '/^\[Formats\]/,/^\[/s/^LANG=//p' "$f"); x=$(sed -n '/^\[Translations\]/,/^\[/s/^LANGUAGE=//p' "$f")
    [ -n "$l" ] && [ -n "$list" ] || list=$x
    l=${l:-${list%%:*}}
  fi
  case $l in ''|C|C[.@]*|POSIX|POSIX[.@]*) echo en; return ;; esac
  list=${list:-$l}; for x in ${list//:/ }; do case ${x%%[_.@]*} in tr) echo tr; return ;; en|C) break ;; esac; done
  echo en
}
local L; L=$(lang)
say() {       # every text of this script, whole sentences: say <key> [value]
  local k=$1 v=${2:-} t
  case $L:$k in
    tr:root) t="Bunu root olarak çalıştırma." ;;                                                 *:root) t="Do not run this as root." ;;
    tr:gone) t="Temalar kurulu ama hfk-plasma komutu yerinde yok. uninstall.sh dosyasını indirilen klasörün içinden çalıştır." ;;
    *:gone) t="The themes are installed but their command hfk-plasma is gone. Run uninstall.sh from inside the downloaded folder." ;;
    tr:nothing) t="Kurulu değil, silinecek bir şey yok." ;;                                      *:nothing) t="Not installed, there is nothing to remove." ;;
    tr:going) t="Eski masaüstüne dönülüyor. Panel bir an kaybolabilir." ;;                       *:going) t="Going back to your old desktop. The panel may disappear for a moment." ;;
    tr:failed) t="Tamamlanamadı. Ayarlarının yedekleri duruyor, yeniden çalıştırabilirsin:" ;;   *:failed) t="It did not finish. The backups of your settings are still there and you can run it again:" ;;
    tr:removed) t="Silinenler:" ;;                                                               *:removed) t="Removed:" ;;
    tr:kept) t="Ayarlarının yedekleri burada duruyor: $v (backup-before-restore-…: panel düzeni ve ayarların az önceki hâli)" ;;
    *:kept) t="The backups of your settings are kept in: $v (backup-before-restore-…: your panels and settings as they were just now)" ;;
    *) t=$k ;;
  esac
  printf '%s\n' "$t"
}
[ "$(id -u)" != 0 ] || { say root >&2; exit 1; }
local data=$HOME/.local/share me=$HOME/.local/bin/hfk-plasma here out
[ -n "${BASH_SOURCE[0]:-}" ] && here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || here=
ours() { head -c 400 "$me" 2>/dev/null | grep -q "hfk-plasma: HFK Plasma"; }      # another program of that name is neither run nor removed
ours || { [ -n "$here" ] && [ -f "$here/tools/hfk-plasma" ] && [ -d "$data/hfk-plasma" ] && me=$here/tools/hfk-plasma; }
ours || [ ! -d "$data/hfk-plasma/themes" ] || { say gone >&2; exit 1; }
ours || { say nothing; exit 0; }
say going
pkill -u "$(id -u)" -f 'plasmawindowed org.hfk.appearance' 2>/dev/null
out=$(python3 "$me" uninstall 2>&1) || { say failed >&2; echo "$out" >&2; exit 1; }
say removed
grep '^  /' <<<"$out" | sed "s#^  $HOME#  ~#"
[ ! -d "$data/hfk-plasma-backups" ] || say kept "$data/hfk-plasma-backups"
}
main "$@"
