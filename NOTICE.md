# Where everything comes from

Our own work is under the MIT License (`LICENSE`). `REUSE.toml` says it file by file; the licence texts are in `LICENSES/`.
This list was made on 2026-12-30 by looking into the files. The scripts that drew the files are not part of this repository.

| What | Origin | Licence |
|---|---|---|
| Docks, panels, shared core, tools, installer | written for this project | MIT |
| Colour schemes `designs/*/colors.colors` | written by a script of ours from values chosen for each theme. Group and key names are KDE's file format | MIT |
| Panel frames `designs/*/desktoptheme` | drawn by the same scripts; `panel-background.svgz` is an empty frame | MIT |
| Window frames and buttons, terminal colours, GTK styles `windows/out` | drawn and written by a script of ours | MIT |
| Folder, file type and emblem icons `icons/out` | drawn by a script of ours, large sizes rendered with Blender. Blender's licence does not extend to its pictures. The letters on two file types ("PDF", "Aa") are outlines of IBM Plex | MIT |
| Wallpapers and previews | made with an AI image generator, see below | see below |

## Generated pictures
The five wallpapers were made with ChatGPT (OpenAI, gpt-image). `designs/*/wallpaper.png` are enlarged and retouched copies; that step loses the signed origin data (C2PA) of the originals. The previews are screenshots with these pictures behind the dock.

Whether anybody holds a copyright in an AI picture is unsettled and depends on the country. OpenAI's terms hand over to the user whatever rights OpenAI may have, and say that other users may get similar pictures. We promise nothing beyond that: not that the pictures are protected, not that they are free of other people's rights. They are not under the MIT License.

## Not included, only used from your computer
- **Breeze icons** (KDE, LGPL-3.0-or-later with KDE's clause on later versions; some files differ). Signs such as Wi-Fi, volume or arrows, and every icon we did not draw, are read from the installed Breeze while the themes run. `icons/links.py` makes links to it at install time. No Breeze file is in this repository. The preview screenshots do show some Breeze icons.
- **Dolphin** (KDE, GPL-2.0-or-later). We ship a small file with only our tool bar; KDE's library adds it to the menus of the installed Dolphin.
- **Plasma, KWin, Qt, Konsole, GTK**: used as installed. Some Plasma parts we use are private modules of KDE that can change with any version.
- **Program icons and names** belong to their owners and come from the installed programs. The one exception is Dolphin: it gets the plain folder of our own icon sets.

## Fonts
No font file is included; the themes only name them. Without a font the system takes another.

| Font | Used by | Licence, read at the source |
|---|---|---|
| IBM Plex Sans, Serif, Mono | Duman; Mono in every terminal | SIL Open Font License 1.1, reserved name "Plex" ([IBM/plex](https://github.com/IBM/plex)) |
| Space Grotesk | Mono, Berrak | SIL Open Font License 1.1 ([floriankarsten/space-grotesk](https://github.com/floriankarsten/space-grotesk)) |
| Ubuntu Sans | Şafak, Ada | Ubuntu Font Licence 1.0 ([canonical/Ubuntu-Sans-fonts](https://github.com/canonical/Ubuntu-Sans-fonts)) |

## Not known
- Which pictures the image generator learned from.
- Whether single QML parts resemble KDE's own code: they carry no foreign notice, but they were not compared with KDE's sources.
