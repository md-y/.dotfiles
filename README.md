# .dotfiles

These are my personal dotfiles for NixOS.

## Layout

- `hosts/`: one directory per machine. Each imports the modules it needs.
- `modules/`: NixOS modules. `common.nix` applies to every host, the rest are opt-in.
- `home/`: home-manager config and personal tools for `sam`.
- `shells/`: dev shells, such as `nix develop ~/.dotfiles#python`.
- `overlays/`: package overlays, including `pkgs.unstable`.
- `secrets/`: agenix secrets.

To add a machine, create `hosts/NAME/default.nix` and add its name to the list in `flake.nix`.

Before committing, run:
```bash
nix fmt
nix flake check
```

## Setting Up WSL2

1. Follow the NixOS WSL2 [instructions](https://github.com/nix-community/NixOS-WSL).
2. Follow the [instructions](https://nix-community.github.io/NixOS-WSL/how-to/change-username.html) to change the username to `sam`.
3. Temporarily install `git`:
```bash
nix-shell -p git
```
4. Clone this repository to `~/.dotfiles`:
```bash
git clone https://github.com/md-y/.dotfiles ~/.dotfiles
```
5. Rebuild the system using the appropriate host name:
```bash
sudo nixos-rebuild switch --flake ~/.dotfiles#HOSTNAME
```
6. Restart WSL2

Occasionally, run:
```bash
nix flake update
```

## Standalone

1. Setup NixOS using [manual](https://nixos.org/manual/nixos/stable/).
2. Use default configuration, but add new user `sam` like so:
```nix
# configuration.nix
users.users.sam = {
  isNormalUser = true;
  description = "sam";
  extraGroups = [ "wheel" "networkmanager" ];
  initialPassword = "temp";
};
```
3. Log into NixOS using `sam`
4. Clone this repository to `~/.dotfiles`:
```bash
git clone https://github.com/md-y/.dotfiles ~/.dotfiles
```
5. Rebuild the system using the appropriate host name:
```bash
sudo nixos-rebuild switch --flake ~/.dotfiles#HOSTNAME
```

### Laptop (Framework 13)

`hosts/laptop/hardware-configuration.nix` is a placeholder until NixOS is installed. Do not switch to this configuration from WSL.

1. Disable Secure Boot in the BIOS.
2. Install NixOS with the user `sam`, choosing disk encryption if wanted.
3. Clone this repository as above, then replace the placeholder. Flakes ignore untracked files, so the file must stay tracked:
```bash
cp /etc/nixos/hardware-configuration.nix ~/.dotfiles/hosts/laptop/
```
4. If `/etc/nixos/configuration.nix` contains `boot.initrd.luks` lines, copy them to `hosts/laptop/default.nix`. The installer can put the encrypted swap device there.
5. Build and reboot:
```bash
sudo nixos-rebuild boot --flake ~/.dotfiles#laptop
```

## Dev Shells with direnv

[direnv](https://direnv.net) loads a dev shell when you `cd` into a project and unloads it when you leave. To set it up, run `dec` with the name of a shell from `shells/`:
```bash
cd ~/my-project
dec python
```

This creates an `.envrc` that points at the shell in this repository, then allows it. Running `dec` without a name lists the available shells.

- The prompt shows which shell is active, such as `pya`, or `nix` if there is none.
- [nix-direnv](https://github.com/nix-community/nix-direnv) caches each shell in the project's `.direnv` directory and protects it from garbage collection. Delete `.direnv` to free the space.
- The environment reloads when the shell's file, `flake.nix` or `flake.lock` changes. To force it, run `nix-direnv-reload`.
- After editing an `.envrc` by hand, run `direnv allow` again.
- `.envrc` and `.direnv` are ignored by git everywhere. To commit an `.envrc`, use `git add -f .envrc`.
- For a project with its own `flake.nix`, write an `.envrc` containing `use flake` instead of using `dec`.

For a one-off shell, use an alias such as `pya` or `jsa` instead.

## Secret Management

Secrets are managed using [agenix](https://github.com/ryantm/agenix).

First, you (the user) need an SSH Key (use default settings):
```bash
ssh-keygen -t ed25519
```

Remember the new key, or access an old one via:
```bash
cat ~/.ssh/id_ed25519.pub
```

To get the key of the host (root), use:
```bash
cat /etc/ssh/ssh_host_ed25519_key.pub
```

Use these public keys inside `secrets/secrets.nix`. This script is used to declare secrets and who can access them.

To generate the secrets, use this command inside the `secrets` dir:
```bash
agenix -e SECRET_NAME.age
```
