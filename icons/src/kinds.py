"""What is drawn, and the icon names it answers to: the first name is the file, links.py makes links for the others. Plain data, no imports."""
FOLDERS = {
    "folder": (None, ["folder", "inode-directory", "stock_folder", "folder-grey", "folder-activities"]),
    "folder-open": (None, ["folder-open", "folder-drag-accept"]),
    "documents": ("documents", ["folder-documents", "folder-text", "folder-txt", "folder-notes", "folder-log", "folder-print", "folder-sign", "folder-presentation", "folder-table", "folder-chart", "folder-calculate"]),
    "pictures": ("pictures", ["folder-pictures", "folder-picture", "folder-image", "folder-images", "folder-image-people"]),
    "music": ("music", ["folder-music", "folder-sound", "library-music", "folder-podcast"]),
    "videos": ("videos", ["folder-videos", "folder-video"]),
    "downloads": ("downloads", ["folder-downloads", "folder-download"]),
    "desktop": ("desktop", ["user-desktop", "folder-desktop", "desktop", "folder-windows", "folder-mac", "folder-android"]),
    "home": ("home", ["user-home", "folder-home"]),
    "code": ("code", ["folder-development", "folder-script", "folder-git", "folder-build", "folder-html", "folder_html", "folder-java", "folder-crash"]),
    "games": ("games", ["folder-games", "folder-godot"]),
    "cloud": ("cloud", ["folder-cloud", "folder-dropbox", "folder-gdrive", "folder-onedrive", "folder-owncloud"]),
    "lock": ("lock", ["folder-locked", "folder-encrypted", "folder-root"]),
    "unlock": ("unlock", ["folder-unlocked", "folder-decrypted"]),
    "link": ("link", ["inode-symlink", "folder-link"]),
    "templates": ("templates", ["folder-templates"]),
    "share": ("share", ["folder-publicshare", "folder-public"]),
    "globe": ("globe", ["folder-network", "folder-remote", "network-workgroup"]),
    "recent": ("recent", ["folder-recent", "folder-temp"]),
    "star": ("star", ["folder-favorites", "folder-bookmark", "favorites", "folder-important"]),
    "mail": ("mail", ["folder-mail"]),
    "package": ("package", ["folder-docker", "folder-appimage", "folder-flatpak", "folder-snap", "folder-deb", "folder-rpm", "folder-tar", "folder-extension"]),
    "book": ("book", ["folder-book", "folder-library", "folder-comic", "folder-language"]),
    "paint": ("paint", ["folder-paint", "folder-design", "folder-drawing", "folder-blender"]),
    "database": ("database", ["folder-database"]),
}
# the colours of Dolphin's folder menu, quiet enough to stand beside every theme
TINTS = {"red": "#c4524a", "orange": "#d08442", "yellow": "#d3b04c", "green": "#6f9f62", "cyan": "#4f9fa6", "blue": "#5585b8", "violet": "#8573a8", "magenta": "#b0607f", "brown": "#8a6448", "black": "#17181a"}
FOLDERS.update({f"tint-{k}": (None, [f"folder-{k}"]) for k in TINTS})
TRASH = {"trash-empty": ["user-trash", "folder-trash"], "trash-full": ["user-trash-full"]}
APPS = ["org.kde.dolphin", "system-file-manager"]   # the plain folder again
EMBLEMS = {"link": ["emblem-symbolic-link"], "lock": ["emblem-locked", "emblem-encrypted-locked", "emblem-readonly"], "unlock": ["emblem-unlocked", "emblem-encrypted-unlocked"], "share": ["emblem-shared"], "star": ["emblem-favorite"]}
# the drawing on the sheet, and the names
TYPES = {
    "text": ("lines", "text-plain text-x-generic text-x-log text-x-readme text-markdown text-x-changelog text-richtext"),
    "pdf": ("PDF", "application-pdf application-postscript image-x-eps application-epub+zip"),
    "word": ("para", "x-office-document application-msword application-vnd.openxmlformats-officedocument.wordprocessingml.document application-vnd.oasis.opendocument.text application-rtf"),
    "sheet": ("cells", "x-office-spreadsheet text-csv application-vnd.ms-excel application-vnd.openxmlformats-officedocument.spreadsheetml.sheet application-vnd.oasis.opendocument.spreadsheet"),
    "slides": ("bars", "x-office-presentation application-vnd.ms-powerpoint application-vnd.openxmlformats-officedocument.presentationml.presentation application-vnd.oasis.opendocument.presentation"),
    "image": ("pictures", "image-x-generic image-png image-jpeg image-svg+xml image-webp image-gif image-bmp image-tiff"),
    "audio": ("music", "audio-x-generic audio-mpeg audio-x-wav audio-flac audio-x-flac audio-ogg audio-mp4"),
    "video": ("videos", "video-x-generic video-mp4 video-x-matroska video-webm video-quicktime"),
    "code": ("code", "text-x-script text-x-python text-x-c++src text-x-csrc text-x-c++hdr text-x-chdr text-x-java text-rust text-css text-html text-xml application-xml application-json application-javascript text-javascript application-x-shellscript application-x-yaml application-toml application-typescript text-x-qml text-x-cmake text-x-patch text-x-java-source"),
    "archive": ("zip", "package-x-generic application-zip application-x-compressed-tar application-x-tar application-x-7z-compressed application-x-rar application-vnd.rar application-gzip application-x-bzip application-x-xz-compressed-tar application-zstd application-x-archive application-x-deb application-x-rpm application-vnd.debian.binary-package application-x-java-archive"),
    "program": ("gear", "application-x-executable application-x-sharedlib application-x-ms-dos-executable application-x-msdownload application-vnd.appimage application-vnd.microsoft.portable-executable application-x-desktop"),
    "disk": ("disc", "application-x-cd-image application-x-raw-disk-image application-vnd.efi.iso"),
    "font": ("A", "font-x-generic font-ttf font-otf application-x-font-ttf application-x-font-otf"),
    "unknown": (None, "unknown application-octet-stream"),
}
