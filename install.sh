#!/usr/bin/env bash
# Installs the desktop themes for KDE Plasma 6 into your home folder. No root, no build, nothing outside your home.
#   ./install.sh                  installs, asks which theme to put on
#   ./install.sh --theme duman    installs and puts Duman on, no questions
#   curl -fsSL https://raw.githubusercontent.com/<REPO>/main/install.sh | bash
# Undo: uninstall.sh
REPO="hasan-furkan/hfk-plasma"      # on GitHub; the only place where the name stands
BRANCH="main"
SOURCE="${HFK_PLASMA_SOURCE:-https://github.com/$REPO/archive/refs/heads/$BRANCH.tar.gz}"

main() {      # a function, so that a download that breaks off runs nothing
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
    tr:usage) t="Kullanım: install.sh [--theme <ad>]" ;;                                  *:usage) t="Usage: install.sh [--theme <name>]" ;;
    tr:root) t="Bunu root olarak çalıştırma. Temalar senin ev klasörüne kurulur." ;;      *:root) t="Do not run this as root. The themes go into your own home folder." ;;
    tr:noplasma) t="KDE Plasma 6 bulunamadı. Bu temalar yalnız onunla çalışır." ;;        *:noplasma) t="KDE Plasma 6 was not found. These themes work only with it." ;;
    tr:oldplasma) t="Bu bilgisayarda Plasma $v var. Temalar Plasma 6 ister." ;;           *:oldplasma) t="This computer has Plasma $v. The themes need Plasma 6." ;;
    tr:nosession) t="Bunu açık bir Plasma (Wayland) oturumunun içinden çalıştır." ;;      *:nosession) t="Run this from inside a running Plasma (Wayland) session." ;;
    tr:x11) t="Bu oturum X11 ile açılmış. Çıkış yap ve girişte \"Plasma (Wayland)\" seç." ;;  *:x11) t="This is an X11 session. Log out and choose \"Plasma (Wayland)\" at login." ;;
    tr:python) t="Python 3.9 veya yenisi gerekli. Dağıtımının python3 paketini kur." ;;   *:python) t="Python 3.9 or newer is needed. Install the python3 package of your distribution." ;;
    tr:programs) t="Eksik programlar: $v. Dağıtımının paketleriyle kurup yeniden dene." ;; *:programs) t="Missing programs: $v. Install them from your distribution and try again." ;;
    tr:modules) t="Plasma'nın şu parçaları eksik: $v. Dağıtımının paketleriyle kurup yeniden dene." ;; *:modules) t="These parts of Plasma are missing: $v. Install them from your distribution and try again." ;;
    tr:empty) t="Not: şu parçalar kurulu olmadığı için dock'ta boş kalır: $v" ;;          *:empty) t="Note: these are not installed and stay empty in the dock: $v" ;;
    tr:fonts) t="Not: şu yazı tipleri kurulu değil, yerlerine sistemin yazısı kullanılır: $v" ;; *:fonts) t="Note: these fonts are not installed, the font of your system is used instead: $v" ;;
    tr:norepo) t="Bu dosyanın yanında temalar yok ve GitHub adresi henüz yazılmamış." ;;   *:norepo) t="There are no themes beside this file and the GitHub address is not set yet." ;;
    tr:loading) t="Temalar indiriliyor…" ;;                                               *:loading) t="Downloading the themes…" ;;
    tr:noload) t="İndirilemedi: $v" ;;                                                    *:noload) t="The download failed: $v" ;;
    tr:other) t="$v başka bir program. Hiçbir şey kurulmadı; onu taşı ya da yeniden adlandır, sonra yeniden dene." ;; *:other) t="$v is another program. Nothing was installed; move or rename it and try again." ;;
    tr:installing) t="Kuruluyor: $v" ;;                                                   *:installing) t="Installing: $v" ;;
    tr:failed) t="Kurulum tamamlanamadı:" ;;                                              *:failed) t="The installation did not finish:" ;;
    tr:nosuch) t="Böyle bir tema yok: $v" ;;                                              *:nosuch) t="There is no such theme: $v" ;;
    tr:which) t="Hangisi takılsın? Adını yaz; boş bırakırsan resimlerden seçersin: " ;;   *:which) t="Which one do you want to put on? Type its name, or press Enter to choose from pictures: " ;;
    tr:changing) t="Takılıyor: $v. Panel bir an kaybolabilir." ;;                         *:changing) t="Putting on: $v. The panel may disappear for a moment." ;;
    tr:partly) t="Tema takılırken sorun çıktı:" ;;                                        *:partly) t="Something went wrong while putting the theme on:" ;;
    tr:done) t="Hazır. Temayı değiştirmek için: dock'a sağ tık > Görünüm, uygulama menüsünde Görünüm ya da Sistem Ayarları > Global Tema." ;;
    *:done) t="Ready. To change the theme: right click on the dock > Appearance, \"Appearance\" in the application menu, or System Settings > Global Theme." ;;
    tr:update) t="Takılı tema yenilendi. Yeni sürüm bir sonraki oturumda görünür." ;;     *:update) t="The theme in use was updated. You will see the new version after the next login." ;;
    tr:undo) t="Geri almak için: uninstall.sh" ;;                                         *:undo) t="To undo everything: uninstall.sh" ;;
    *) t=$k ;;
  esac
  printf '%s' "$t"
}
line() { say "$@"; echo; }
die() { line "$@" >&2; exit 1; }

local theme="" asked=no
while [ $# -gt 0 ]; do
  case $1 in
    --theme) [ $# -ge 2 ] || die usage; theme=$2; asked=yes; shift 2 ;;
    --theme=*) theme=${1#*=}; asked=yes; shift ;;
    -h|--help) line usage; exit 0 ;;
    *) die usage ;;
  esac
done

# ---- can it work here?
[ "$(id -u)" != 0 ] || die root
command -v plasmashell >/dev/null || die noplasma
[ "${XDG_SESSION_TYPE:-}" != x11 ] || die x11
[ -n "${WAYLAND_DISPLAY:-}" ] && [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ] || die nosession
local v; v=$(plasmashell --version 2>/dev/null | sed -n 's/^plasmashell \([0-9.]*\).*/\1/p')
case $v in 6.*) ;; "") die noplasma ;; *) die oldplasma "$v" ;; esac
python3 -c 'import sys; sys.exit(sys.version_info < (3, 9))' 2>/dev/null || die python
local p missing=""
for p in gdbus pgrep kreadconfig6 plasmawindowed plasma-apply-desktoptheme plasma-apply-lookandfeel; do command -v $p >/dev/null || missing="$missing, $p"; done
[ -z "$missing" ] || die programs "${missing#, }"

# ---- the files: beside this script, or from GitHub
local here=""; tmp=""      # tmp is global: the trap runs after main
[ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ] && here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
if [ -z "$here" ] || [ ! -f "$here/tools/hfk-plasma" ]; then
  [ "$REPO" != "OWNER/REPOSITORY" ] || [ -n "${HFK_PLASMA_SOURCE:-}" ] || die norepo
  for p in curl tar; do command -v $p >/dev/null || die programs $p; done
  tmp=$(mktemp -d) || exit 1; trap 'rm -rf "${tmp:?}"' EXIT
  line loading
  curl -fsSL "$SOURCE" -o "$tmp/themes.tar.gz" && mkdir "$tmp/themes" && tar -xzf "$tmp/themes.tar.gz" -C "$tmp/themes" --strip-components=1 || die noload "$SOURCE"
  here=$tmp/themes; [ -f "$here/tools/hfk-plasma" ] || die noload "$SOURCE"
fi

# ---- what the docks import. A missing module of core/services only leaves its panel empty; any other one stops the dock
local qml="" d
for d in "$(qtpaths6 --query QT_INSTALL_QML 2>/dev/null)" "$(qmake6 -query QT_INSTALL_QML 2>/dev/null)" /usr/lib/qt6/qml /usr/lib64/qt6/qml /usr/lib/*/qt6/qml /run/current-system/sw/lib/qt-6/qml; do
  [ -n "$d" ] && [ -d "$d/org/kde/plasma" ] && { qml=$d; break; }
done
if [ -n "$qml" ]; then      # not found: no guess, the dock itself will tell
  local m needed="" empty=""
  lacks() { grep -rhoE '^import (org\.kde|Qt)[A-Za-z0-9.]*' "$@" --include=*.qml | awk '{print $2}' | sort -u | while read -r m; do [ -e "$qml/${m//.//}/qmldir" ] || printf ', %s' "$m"; done; }
  needed=$(lacks "$here"/core/{shell,ui} "$here"/core/{Data,Look,Demo}.qml "$here"/designs/*/plasmoid "$here/appearance")
  [ -z "$needed" ] || die modules "${needed#, }"
  empty=$(lacks "$here/core"); [ -z "$empty" ] || line empty "${empty#, }"
fi
if command -v fc-list >/dev/null; then
  local f fonts; fonts=$(fc-list : family); missing=""
  for f in "IBM Plex Sans" "IBM Plex Serif" "IBM Plex Mono" "Ubuntu Sans" "Space Grotesk"; do grep -qF "$f" <<<"$fonts" || missing="$missing, $f"; done
  [ -z "$missing" ] || line fonts "${missing#, }"
fi

# ---- installing. The command puts itself into ~/.local/bin, with its lock held; another program of that name there stays
local names="" dirs=() out bin=$HOME/.local/bin
for d in "$here"/windows/out/*/; do d=$(basename "$d"); [ -f "$here/designs/$d/preview.png" ] && { names="$names, $d"; dirs+=("$here/designs/$d"); }; done
names=${names#, }
[ $asked = no ] || [ -d "$here/windows/out/$theme" ] && [ "$theme" = "$(basename "$theme")" ] || die nosuch "$theme ($names)"
if [ -e "$bin/hfk-plasma" ] || [ -L "$bin/hfk-plasma" ]; then head -c 400 "$bin/hfk-plasma" 2>/dev/null | grep -q "hfk-plasma: HFK Plasma" || die other "$bin/hfk-plasma"; fi
line installing "$names"
out=$(python3 "$here/tools/hfk-plasma" install "${dirs[@]}" 2>&1) || { line failed >&2; echo "$out" >&2; exit 1; }
grep -E '^(Warning|Uyar[^:]*):' <<<"$out" || true

# ---- which one?
if [ $asked = no ] && { : </dev/tty; } 2>/dev/null; then      # when this comes through a pipe, the keyboard is /dev/tty
  while :; do
    printf '\n%s\n' "$names" >/dev/tty; say which >/dev/tty; IFS= read -r theme </dev/tty || theme=""
    theme=$(tr -d '[:space:]' <<<"$theme" | tr '[:upper:]' '[:lower:]')
    [ -z "$theme" ] && break
    [ "$theme" = "$(basename "$theme")" ] && [ -d "$here/windows/out/$theme" ] && break
    line nosuch "$theme" >/dev/tty
  done
fi
if [ -n "$theme" ]; then
  line changing "$theme"
  out=$("$bin/hfk-plasma" use "$theme" 2>&1) || { line partly >&2; echo "$out" >&2; exit 1; }
  [ ! -f "$HOME/.local/share/hfk-plasma/themes/$theme/old-version-runs" ] || line update
else
  theme=$(cat "$HOME/.local/share/hfk-plasma/current" 2>/dev/null) || theme=""
  [ -z "$theme" ] || [ ! -f "$HOME/.local/share/hfk-plasma/themes/$theme/old-version-runs" ] || line update
  setsid -f "$bin/hfk-plasma" picker >/dev/null 2>&1 </dev/null
fi
echo; line done; line undo
}
main "$@"
