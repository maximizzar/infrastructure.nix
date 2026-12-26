default:
    just --list

annotate *files:
    reuse annotate \
        --copyright="maximizzar <mail.maximizzar.de>" \
        --license="GPL-3.0-or-later" "{{ files }}"

    reuse lint

# Build a QCow2 Disk-Image
build-disk-image flake:
    nix build .#{{ flake }}-image

# Get Rid of log files from deploy-rs
clean-logs:
    rm logs/*.log

# Push a QCow2 Disk-Image to a remote
push-disk-image host remote_path:
    scp result/main.qcow2 {{ host }}:{{ remote_path }}

# Deploy a flake target to a remote
deploy flake host:
    nixos-rebuild switch --flake .#{{ flake }} --target-host "{{ host }}" --sudo

# Deploy and build a flake on a remote target
deploy-build-remote flake host:
    nixos-rebuild switch --flake .#{{ flake }} --target-host "{{ host }}" --build-host "{{ host }}" --sudo

# Deploy a flake to local system
deploy-local flake:
    sudo nixos-rebuild switch --flake .#{{ flake }}

# Use deploy-rs to deploy a group of hosts
deploy-group group:
    deploy . --log-dir ./logs --skip-checks --groups {{ group }} --fast-connection true -- --show-trace

# Prompts for a password and hashes it with argon2
hash-password:
    authelia crypto hash generate argon2

# Generates a OIDC client_secret (plain and hash)
generate-client-secret:
    authelia crypto hash generate pbkdf2 --variant sha512 --random --random.length 48 --random.charset alphanumeric

# Edit Secrets from a specified host
edit-secrets site host:
    sops edit modules/hosts/{{ site }}/{{ host }}/secrets.yaml

update-secrets site host:
    sops updatekeys modules/hosts/{{ site }}/{{ host }}/secrets.yaml

# Get a Hosts age key using ssh-to-age
get-agekey host:
    nix-shell -p ssh-to-age --run 'ssh-keyscan {{ host }} | ssh-to-age'

test-build host:
    nix build .#nixosConfigurations.{{ host }}.config.system.build.toplevel --no-link

# Updates nvfetcheres _sources and generates a git commit with changes
update-nvfetcher:
    @echo "saving current workspace state..."
    git stash push -m "temp-stash-for-nvfetcher"

    @echo "Updating nvfetcher sources"
    nvfetcher

    @echo "Committing sources"
    git add _sources
    git commit -m "chore(nvfetcher): update sources"

    @echo "Restoring workspace..."
    git stash pop

# Updates the devenv Lockfile and generates git commit with changes
update-devenv:
    @echo "Saving current workspace state..."
    git stash push -m "temp-stash-for-update"

    @echo "Updating devenv.lock..."
    devenv update

    @echo "Committing lockfile..."
    git add devenv.lock
    git commit -m "chore(devenv): update lockfile"

    @echo "Restoring workspace..."
    git stash pop

# Updates Lockfile and generates git commit with changes
update-flake:
    @echo "Saving current workspace state..."
    git stash push -m "temp-stash-for-update"

    @echo "Updating flake.lock..."
    nix flake update

    @echo "Committing lockfile..."
    git add flake.lock
    git commit -m "chore(flake): update lockfile"

    @echo "Restoring workspace..."
    git stash pop
