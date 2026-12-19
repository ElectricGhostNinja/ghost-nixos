# ghost-nixos

NixOS flake for my machines using the **dendritic pattern**: every `.nix` file
under `modules/` is a [flake-parts](https://flake.parts) module, auto-imported by
[import-tree](https://github.com/denful/import-tree). Files contribute *features*
to `flake.modules.<class>.<name>` (`nixos`, `homeManager`), and hosts compose
features. Paths containing `/_` are ignored.

```
modules/
├── flake-parts.nix          # systems, flake.modules option, formatter
├── system/                  # nix, base, boot (Limine), btrfs, performance, home-manager
├── desktop/                 # plasma, noctalia, audio, fonts, bluetooth, printing
├── programs/                # apps, gaming, jellyfin, dev, emacs, neomacs, mail, mega, ghostty, git, ssh
├── shell/zsh/               # zsh (nixos + homeManager halves) + vendored *.zsh files
├── users/ghost.nix          # NixOS user + home-manager profile
└── hosts/ninja-pc/          # composition, hardware, disko layout, external drives, test VM
```

Adding a host (e.g. the future laptop): create `modules/hosts/<name>/` with a
`default.nix` that defines `flake.nixosConfigurations.<Name>` and
`flake.modules.nixos.<name>` importing the features it wants, plus its own
`hardware.nix` and `disko.nix`.

## Desktops

Pick in `modules/hosts/ninja-pc/default.nix` imports, then rebuild:

| imports | login screen | sessions |
|---|---|---|
| `plasma` + `noctalia` (current) | Plasma Login Manager | Plasma **or** Umbriel/Noctalia |
| `noctalia` only | noctalia-greeter | Umbriel/Noctalia (+ GNOME Keyring) |
| `plasma` only | Plasma Login Manager | Plasma |

Noctalia family: Umbriel compositor (+ its portal), Noctalia shell, Luciole file
manager, noctalia-greeter. Umbriel config = packaged defaults + Noctalia's
generated colors + Noctalia's recommended look (blur, borders, rounded corners)
(`modules/desktop/noctalia.nix`).

Umbriel keys: `Mod` launcher · `Mod+Return` Ghostty · `Mod+E` Luciole · `Mod+D` NeoSimple app launcher ·
`Mod+S` control center · `Mod+Comma` Noctalia settings · `Alt+Tab` switcher ·
`Mod+Shift+A` screenshot + annotate · media/brightness keys.

Also wired up: lock screen (PAM), night light, monitor brightness over DDC/CI
(`i2c`), screen recorder plugin (gpu-screen-recorder), live theming of Umbriel,
Luciole, btop and Emacs. GTK/Qt/KDE/Ghostty templates are off by default
because they'd also restyle Plasma; turn them on in Settings → Templates.

Terminal file manager: `y` opens yazi and cds to where you quit.

## Test VM

```sh
nix build .#nixosConfigurations.Ninja-PC.config.system.build.vmWithDisko
./result/bin/disko-vm      # real disko layout; log in ghost / changeme
```

The VM has a 3D virtual GPU (needed by Umbriel and Neomacs). On NixOS that
just works. From another distro, Nix's QEMU can't see the host's GL drivers,
so point it at Nix's Mesa:

```sh
M=$(nix build --no-link --print-out-paths .#nixosConfigurations.Ninja-PC.pkgs.mesa)
__EGL_VENDOR_LIBRARY_FILENAMES=$M/share/glvnd/egl_vendor.d/50_mesa.json \
LIBGL_DRIVERS_PATH=$M/lib/dri GBM_BACKENDS_PATH=$M/lib/gbm LD_LIBRARY_PATH=$M/lib \
  ./result/bin/disko-vm
```

## Day to day

```sh
nh os switch          # rebuild + switch (flake path set via programs.nh.flake)
nh os boot            # rebuild, apply on next boot
nix flake update      # bump inputs, then nh os switch
nix fmt               # format
```

## Installing on Ninja-PC

> ⚠️ disko **wipes** `/dev/nvme0n1` (Kingston NV3 1TB). External USB drives are
> not touched.

1. **Back up** to an external drive: `~` (at least `.ssh`, `Documents`,
   `Pictures`, `Projects`, `.fonts`, `.local/share/data/Mega Limited` (MEGA login + syncs), `.config/mozilla` (Firefox profile: bookmarks, toolbar, extensions), `.local/share/Steam` if you don't want to
   redownload, KDE configs in `.config`), and `/var/lib/jellyfin` (needs sudo).
2. Boot the NixOS **minimal ISO** (Ventoy is fine). Get online
   (`nmtui` for Wi-Fi, or plug in ethernet).
3. Fetch the config and partition/format/mount with disko:
   ```sh
   git clone https://github.com/ElectricGhostNinja/ghost-nixos /tmp/cfg
   sudo nix --experimental-features "nix-command flakes" \
     run github:nix-community/disko/latest -- \
     --mode destroy,format,mount --flake /tmp/cfg#Ninja-PC
   ```
4. Optional sanity check of hardware modules:
   `nixos-generate-config --no-filesystems --show-hardware-config --root /mnt`
   and compare with `modules/hosts/ninja-pc/hardware.nix`.
5. Install:
   ```sh
   # The --option lines let the installer download prebuilt Neomacs instead
   # of compiling it (the installed system has these caches configured).
   sudo nixos-install --flake /tmp/cfg#Ninja-PC --no-root-passwd \
     --option extra-substituters "https://eval-exec.cachix.org https://nix-wpe-webkit.cachix.org" \
     --option extra-trusted-public-keys "eval-exec.cachix.org-1:xvopUI7X7+Vt1gaSsWJ0PQFPP66vs8v5iIaz6boxf64= nix-wpe-webkit.cachix.org-1:ItCjHkz1Y5QcwqI9cTGNWHzcox4EqcXqKvOygxpwYHE="
   sudo cp -r /tmp/cfg /mnt/home/ghost/nixos-config
   sudo chown -R 1000:1000 /mnt/home/ghost/nixos-config
   reboot
   ```
6. Log in as `ghost` / `changeme`, run `passwd`. Restore backups selectively —
   **don't** restore `~/.config/zsh`, `~/.ssh/config`, `~/.config/ghostty` or `~/.config/autostart/megasync.desktop`
   (home-manager owns those now). `~/.config/emacs` (NeoSimple) is cloned automatically and stays a normal git checkout: edit, commit and `git pull` it there.
   **Firefox:** NixOS's Firefox is a different install, so it ignores the old
   profile choice and would open an empty profile. Run `firefox -P` once and
   pick `default-release` (untick "ask at startup"), or just sign in to
   Firefox Sync.
7. **Mail (mu4e):** run `mail-setup --passwords ~/Documents/passwords.txt a@gmail.com b@gmail.com ...`
   (all accounts, first = default sender; without `--passwords` it prompts).
   It writes the personal mail files (kept out of git, since this repo is
   public), stores the Gmail app passwords (keyring, or
   `~/.local/share/mail-passwords` if the keyring is unavailable) and does the
   first sync into `~/Mail`.
   Then `C-c m` in Emacs/Neomacs. See `modules/programs/mail/`.
8. **Games on the external drive** — see below. Nothing needs re-downloading.

## Games on the external `STEAM GAMES` drive

The drive automounts at `/mnt/STEAM GAMES` on first access (plug in any time).
Inside Wine/Proton it is drive `K:`. Everything big lives here so a reinstall
never re-downloads games.

| What | Where on the drive | After a fresh install |
|---|---|---|
| Steam library | `SteamLibrary/` | Steam → Settings → Storage → Add Drive → `/mnt/STEAM GAMES/SteamLibrary` |
| WoW Forever (Battle.net) | `Games/World of Warcraft/` | Add `Battle.net Launcher.exe` as a non-Steam game, compatibility → **GE-Proton**; in Battle.net: WoW → *Locate the game* → `K:\Games\World of Warcraft`. WowUp → `/mnt/STEAM GAMES/Games/World of Warcraft/_forever_/Wow.exe` |
| Heroic (GOG/Epic) games | `Games/<game>/` | Heroic → Settings → install path `/mnt/STEAM GAMES/Games`, prefix folder `/mnt/STEAM GAMES/Games/Prefixes`; then on each game: Install → **Import Game** → its folder |
| Heroic Wine prefixes | `Games/Prefixes/` | picked up automatically once the prefix folder is set |

Battle.net installs into the folder you pick **plus** `World of Warcraft`, so
choose `K:\Games`, not `K:\Games\World of Warcraft`.
