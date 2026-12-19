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
├── programs/                # apps, gaming, jellyfin, dev, emacs, ghostty, git, ssh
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
manager, noctalia-greeter. Umbriel config = packaged defaults + Noctalia autostart
+ `Mod+Return` → Ghostty (`modules/desktop/noctalia.nix`).

## Test VM

```sh
nix build .#nixosConfigurations.Ninja-PC.config.system.build.vmWithDisko
./result/bin/disko-vm      # real disko layout; log in ghost / changeme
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
   `Pictures`, `Projects`, `.fonts`, `.local/share/Steam` if you don't want to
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
   sudo nixos-install --flake /tmp/cfg#Ninja-PC --no-root-passwd
   sudo cp -r /tmp/cfg /mnt/home/ghost/nixos-config
   sudo chown -R 1000:1000 /mnt/home/ghost/nixos-config
   reboot
   ```
6. Log in as `ghost` / `changeme`, run `passwd`. Restore backups selectively —
   **don't** restore `~/.config/zsh`, `~/.ssh/config` or `~/.config/ghostty`
   (home-manager owns those now). `~/.config/emacs` is cloned automatically.
7. **Steam library** (external `STEAM GAMES` drive): plug it in any time — it
   automounts at `/mnt/STEAM GAMES` on first access. Once, in Steam: Settings →
   Storage → Add Drive → `/mnt/STEAM GAMES/SteamLibrary`. Steam picks up the
   existing games; no re-download.
