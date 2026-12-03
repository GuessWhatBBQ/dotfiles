# Kali host

Standalone home-manager config for a Kali VM: the shell from
`home-manager/modules/cli` plus the wezterm config, with a title bar since
Kali's desktop isn't a tiling WM.

| Config      | User   | File          |
| ----------- | ------ | ------------- |
| `kali`      | `kali` | `default.nix` |
| `kali-root` | `root` | `root.nix`    |

## Switching

Run from the repo root.

```sh
# as the kali user
nh home switch .

# as root (sudo -i)
nh home switch -c kali-root .
```

Add `-b backup` to move aside any existing files home-manager would overwrite.

`nh home switch .` tries `$USER@$HOSTNAME`, then `$USER`. That finds `kali`
for the kali user, but nothing matches for root, so root needs `-c kali-root`.

Don't write `.#kali-root`. nh takes an attribute after `#` as the full path,
without adding `homeConfigurations.`, and fails with
`does not provide attribute 'packages.x86_64-linux.kali-root'`. Use
`-c <name>` or `.#homeConfigurations.<name>`.

## First-time setup

1. Install Nix with nix-installer, not the scripted nixos.org installer. The
   scripted one makes root's own profile the shared
   `/nix/var/nix/profiles/default`, and root's packages then clash with nix's.

   ```sh
   curl -sSfL https://channels.nixos.org/nix-latest/nix-installer | sh -s -- install --enable-flakes
   ```

2. Clone this repo inside the VM and run the first switch. nh isn't installed
   yet, so run it from nixpkgs:

   ```sh
   nix run nixpkgs#nh -- home switch -b backup -c kali .
   ```

3. For root, from `sudo -i` in the repo:

   ```sh
   nix run nixpkgs#nh -- home switch -b backup -c kali-root .
   chsh -s /usr/bin/zsh root
   ```

After that, use the commands under [Switching](#switching).
