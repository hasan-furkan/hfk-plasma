# HFK Plasma

Five dark desktop themes for KDE Plasma 6. Each one is a whole desktop: a dock in separate pieces, its own panels for network,
Bluetooth, sound, music, clipboard, notifications and calendar, and matching window frames, colours, icons, lock screen
picture and wallpaper.

[Türkçe](README.tr.md)

![Duman](designs/duman/preview-large.jpg)

| Şafak | Mono |
|---|---|
| ![Şafak](designs/safak/preview-large.jpg) | ![Mono](designs/mono/preview-large.jpg) |
| **Ada** | **Berrak** |
| ![Ada](designs/ada/preview-large.jpg) | ![Berrak](designs/berrak/preview-large.jpg) |

## Install

Open a terminal in your Plasma session and run:

```sh
curl -fsSL https://raw.githubusercontent.com/hasan-furkan/hfk-plasma/main/install.sh | bash
```

It asks which theme to put on. Press Enter to choose from pictures instead. Your panel disappears for a moment and comes back
as the dock.

With git, if you want to look at the files first:

```sh
git clone https://github.com/hasan-furkan/hfk-plasma.git
cd hfk-plasma
./install.sh
```

No root and no build. Everything goes into your home folder. Your settings are backed up before the first theme is put on.

**You need** KDE Plasma 6 on Wayland and Python 3.9 or newer. The themes are developed and tested on Plasma 6.6 (Kubuntu).
Other versions may work. If something the dock cannot do without is missing, the installer names it and stops before it
changes anything. If only one panel would stay empty, it says which part is missing and goes on.

**Fonts** are optional: IBM Plex, Ubuntu Sans and Space Grotesk. Without them your system font is used.

## Change the theme

Any of these:

- Right click on the dock, then **Appearance**.
- **Appearance** in the application menu.
- System Settings > Global Theme.
- In a terminal: `hfk-plasma use duman`, or `safak`, `mono`, `ada`, `berrak`.

If the terminal does not find the command, log in again or write `~/.local/bin/hfk-plasma`.

## The command

| | |
|---|---|
| `hfk-plasma` | lists the themes and says which one is on |
| `hfk-plasma use <theme>` | puts a theme on |
| `hfk-plasma picker` | shows the themes with their pictures |
| `hfk-plasma restore` | puts your old desktop back, the themes stay installed |
| `hfk-plasma uninstall` | puts your old desktop back and removes everything |

`restore` also works from a text console (Ctrl+Alt+F3), should the desktop ever not come up. You then see your old desktop after the next login.

## Update

Run the install command again.

## Remove

`hfk-plasma uninstall`, or without the command:

```sh
curl -fsSL https://raw.githubusercontent.com/hasan-furkan/hfk-plasma/main/uninstall.sh | bash
```

Your old desktop comes back. The backups of your settings stay in `~/.local/share/hfk-plasma-backups`.

## Good to know

- **Language.** The docks, the command and the installer speak English and Turkish and follow the language of your system.
  Every other language gets English.
- **Maximised windows.** Duman takes on the colour of the window above it when that window is maximised. For this it looks at
  the lowest two rows of pixels of that window for a moment. Only the colour is kept, in memory. Nothing is saved or sent.
- **Music.** The music piece works with every player that announces itself to the desktop, browsers included. Some players
  give the cover as a web address; the picture is then loaded from there. Nothing else in the
  docks goes online by itself.
- **If the dock does not appear** after the installation, log out and in again. If it is still missing, run
  `hfk-plasma restore` and open an issue with your Plasma version.

## Licence

Our own work is under the [MIT licence](LICENSE). The wallpapers are AI-generated. [NOTICE.md](NOTICE.md) says where
everything comes from. This is an independent project and not affiliated with KDE.
