Ansible playbook setting up my development environment on:

- Debian 11
- Debian 12
- Ubuntu 22.04

Why not manage dotfiles like everyone else?

- Dotfiles are only configuration, they do not manage software installation.
- Most solutions use shell scripts while I prefer Ansible's declarative style.
- Ansible handles encryption of secrets.
- I like Ansible.

## Roles

- `docker`: Latest Docker and Docker Compose are installed.
- `go`: Golang is installed.
- `hashicorp`: Latest Terraform and Packer are installed.
- `helm`: Latest Helm is installed.
- `k3d`: Latest K3d is installed.
- `kubectl`: Latest kubectl is installed.
- `neovim`: Latest NeoVim is installed and configured.
- `ohmyzsh`: Oh My Zsh is installed and configured, along with useful utilities.
- `tmux`: tmux is installed and configured.

## Usage

### How-to create a remote machine

Make sure `kubectl` has the correct context to connect to a cluster with KubeVirt.

Validate `inventory/workstation.kubevirt.yaml` contains the correct SSH jump host
required for connecting to the VM inside the pod network.

Apply the KubeVirt machine:

```
kubectl apply --kustomize manifests/development
```

Go to `playbook` directory, install dependencies in a virtual environment,
and install Galaxy requirements:

```
cd ../playbook
python3 -m venv --system-site-packages .venv
source .venv/bin/activate
pip install --requirement requirements.txt
ansible-galaxy collection install --requirements requirements.yaml
```

Run `main.yaml` playbook:

```
ansible-playbook --inventory=inventory main.yaml
```

The development environment should be all set up.
[Check out the Gotchas section for further setup instructions.](#gotchas)

### How-to apply to local machine

The playbook works best on Ubuntu 22.04 and Debian 12.
It is recommended to use a Debian 12 VM.

Change playbook hosts to `localhost`:

```
sed 's/hosts: workstation/hosts: localhost/' -i playbook/main.yaml
```

Go to `playbook` directory, install dependencies in a virtual environment,
and install Galaxy requirements:

```
cd ../playbook
python3 -m venv --system-site-packages .venv
source .venv/bin/activate
pip install --requirement requirements.txt
ansible-galaxy collection install --requirements requirements.yaml
```

Run `clean.yaml` playbook to perform cleanups from old versions of the playbook:

```
ansible-playbook --ask-become-pass clean.yaml
```

Run `main.yaml` playbook:

```
ansible-playbook --ask-become-pass main.yaml
```

The development environment should be all set up.
[Check out the Gotchas section for further setup instructions.](#gotchas)

### How-To Add Updated NeoVim Plugins Lockfile

Run `:lua vim.pack.update()` inside `nvim` on the workstation, confirm the
update buffer, then fetch the refreshed lockfile back into the role with an
ansible ad hoc command (run from `playbook/`):

```
ansible --inventory=inventory workstation-development-workstation \
  --module-name=ansible.builtin.fetch \
  --args="src=~/.config/nvim/nvim-pack-lock.json dest=roles/neovim/files/ flat=yes"
```

Commit the updated `nvim-pack-lock.json` to the repository.

You can now commit the updated lockfile to the repository.

### How-To Upgrade From Debian 11 to 12

If you still have pets that can not be easily re-imaged you can use the following
commands to upgrade from Debian 11 to 12.

[See official documentation on upgrading](https://wiki.debian.org/DebianUpgrade)
before going through the process.

Make sure your system is fully updated on the older release:

```
sudo apt-get update
sudo apt-get upgrade
sudo apt-get full-upgrade
```

Change system repositories to `bookworm`:

```
sudo sed -i 's/bullseye/bookworm/g' /etc/apt/sources.list
```

You also need to update repositories you manage.
If you only use this playbook to manage your system, you can remove user defined
repositories and run the playbook after the upgrade finished.

```
rm /etc/apt/sources.list.d/*.list
```

Perform the upgrade:
**DO NOT INTERRUPT THESE COMMANDS**

```
sudo apt-get clean
sudo apt-get update
sudo apt-get upgrade
sudo apt-get full-upgrade
```

Restart your system, when running `cat /etc/issue` it should say Debian 12.
It is recommended to apply the playbook now. You may need to perform some
bootstrapping steps again.

### How-To Bootstrap On New Machine

Installing global packages with `pip` on Debian may break system packages.
This playbook both requires Poetry and manages Poetry with `pipx`, making it tricky
to bootstrap on a brand new installation.

Use the following commands to manually install `pipx` and Poetry:

```
sudo apt-get update
sudo apt-get install python3-venv
python3 -m venv .venv
```

Now you can install dependencies as usual:

```
cd playbook
python3 -m venv --system-site-packages .venv
source .venv/bin/activate
pip install --requirement requirements.txt
ansible-galaxy collection install --requirements requirements.yaml
```

You are now ready to run the playbook on your new machine.

### How-To Set Gnome Terminal Theme

[Use Catppuccin Gnome Terminal theme.](https://github.com/catppuccin/gnome-terminal)
In particular, use the Macchiato flavor.

Run the following command:
**Make sure to verify the content of the link before running!**
It is a short Python script.

```
curl -L https://raw.githubusercontent.com/catppuccin/gnome-terminal/v0.2.0/install.py | python3 -
```

You should see profiles for the theme in Gnome Terminal.

## Gotchas

Quirks you might need to work around.

- To apply `tmux` configuration, hit `C-b I`.
- `docker` role does not run on WSL because in WSL Docker is managed by Docker Desktop on Windows.
- `gopls`, `goimport` are not installed automatically.
  Run `go install golang.org/x/tools/gopls@latest` and `go install golang.org/x/tools/cmd/goimports@latest`.
- The playbook has changed a lot over time, run `clean.yaml` playbook before `main.yaml` on previously
  configured machines for best results.
