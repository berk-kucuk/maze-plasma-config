# maze-plasma-config

The **Maze Linux KDE Plasma desktop preset**, extracted from the ISO's
`airootfs` overlay into a pacman package. Everything is seeded through
`/etc/skel`, so each new user inherits the Maze desktop out of the box.

## What's inside

| Path | Contents |
| ---- | -------- |
| `etc/skel/.config/` | Plasma panel/dock layout (`plasma-org.kde.plasma.desktop-appletsrc`), `kwinrc`, `kdeglobals`, `konsolerc`, shortcuts, splash, autostart, … |
| `usr/share/plasma/plasmoids/` | Bundled third-party widgets — latte separator, netspeed, thermal monitor, plasmusic toolbar (system-wide, so package updates reach every user) |
| `usr/share/plasma/look-and-feel/` | The **Maze OLED** (`com.mazelinux.oled`) and **Maze Light** (`com.mazelinux.oled.light`) global themes: defaults, desktop layout, splash and the Global Theme previews |
| `usr/share/color-schemes/` | `MazeDark` and `MazeLight` colour schemes |
| `usr/share/icons/hicolor/scalable/apps/maze-start-symbolic.svg` | Panel launcher icon; Plasma draws it in the theme's text colour (white on Maze OLED, black on Maze Light) |
| `etc/xdg/autostart/`, `usr/local/lib/maze/maze-launcher-icon-migrate` | Runs at every login for every user: moves a launcher still using the old white `maze-simple-logo.png` to `maze-start-symbolic` |
| `etc/xdg/kdeglobals`, `etc/xdg/mimeapps.list` | System defaults: Maze Terminal as terminal, Firefox/Thunderbird default apps |
| `etc/xdg/kded6rc` | Turns off KDE's yearly donation notification for every user, so nobody donates to KDE thinking it is Maze (re-enable in System Settings > Background Services) |
| `usr/local/share/maze/skel-zshrc` | Default Z-shell config, shipped **staged** (not as `/etc/skel/.zshrc`) because `grml-zsh-config` owns that path — `deploy-to-target.sh` / `setup-live-user.sh` copy it into place after install |

These are `/etc/skel` templates (copied into new users' homes at account
creation), not live config, so they are not marked `backup` — existing users are
untouched; only newly created users pick them up.

## Installation

> **Part of Maze Linux.** Every Maze Linux system already has it (pulled in by `maze-meta`). It is built around Maze's own system layout, so installing it on another distribution is not supported.

### From the Maze repository

**On Maze Linux** the repository is already configured:

```bash
sudo pacman -S maze-plasma-config
```

**On Arch Linux and Arch-based distributions**, add the repository once:

1. Import and trust the Maze signing key:

   ```bash
   curl -O https://mazerepo.berkkucukk.com.tr/packages/mazelinux.gpg
   gpg --show-keys --with-fingerprint mazelinux.gpg
   sudo pacman-key --add mazelinux.gpg
   sudo pacman-key --lsign-key 7C4D515A6B930CB04794CEF6147C8159B3E2EE5F
   ```

   The fingerprint `gpg` prints must be `7C4D 515A 6B93 0CB0 4794  CEF6 147C 8159 B3E2 EE5F`.

2. Add the repository to the end of `/etc/pacman.conf`:

   ```ini
   [mazelinux]
   SigLevel = Required DatabaseOptional
   Server = https://mazerepo.berkkucukk.com.tr/packages
   ```

3. Sync and install:

   ```bash
   sudo pacman -Syu maze-plasma-config
   ```

Optionally install `mazelinux-keyring` as well; it keeps the signing key up to date through pacman.

Remove with `sudo pacman -Rns maze-plasma-config`.

### Build from source

```bash
sudo pacman -S --needed base-devel git
git clone https://github.com/berk-kucuk/maze-plasma-config.git
cd maze-plasma-config
makepkg -si
```

## Layout & building

```
maze-plasma-config/
├── PKGBUILD  build.sh  README.md
└── maze-plasma-config/   # payload — verbatim mirror of the target filesystem
    └── etc/skel/...
```

```sh
./build.sh
./build.sh --repo ../MazeLinux/localrepo
```

## Notes

- The bundled plasmoids are third-party pure-QML widgets, installed system-wide
  under `/usr/share/plasma/plasmoids`. Up to 1.2.7-10 they were seeded into each
  home from `/etc/skel`, where no update reached them;
  `maze-plasmoid-migrate` removes those home copies when they are unchanged. It
  runs as `ExecStartPre` of `plasma-plasmashell.service`, not from autostart:
  deleting them while Plasma is loading breaks the widgets for that session.
- `/etc/skel/.zshrc` belongs to grml-zsh-config; `zz-maze-skel-zshrc.hook` puts
  the Maze `.zshrc` back after each grml-zsh-config upgrade.
- The `autostart/maze-apply-wallpaper.desktop` entry references the
  `maze-apply-wallpaper` tool from the **maze-tools** package.
- Global Theme previews are drawn by `./make-previews.sh` from the
  `maze-start-symbolic` mark: white on black for Maze OLED, black on white for
  Maze Light. Re-run it if the mark changes, then bump pkgrel.

## License

Copyright © 2026 Berk Küçük

Released under the GNU General Public License v3.0 — see [LICENSE](LICENSE).
