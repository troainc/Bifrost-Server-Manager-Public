#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
VERSION=v0.1.0-alpha.56.41
# BEGIN SIGNED_RELEASE_BOOTSTRAP
# Local candidate identity. Private signing material is never part of this repository.
readonly RELEASE_SIGNER_SPKI_SHA256=1dba79e7a3d2608b42a5324089d4db548567999210ffbf3dd96ce5cb63a92e6a
fetch_release_asset(){
  local asset="$1" destination="$2"
  python3 - "$VERSION" "$asset" "$destination" "${BIFROST_RELEASE_DIRECTORY:-}" <<'RELEASE_ASSET_PY'
import os,pathlib,re,stat,sys,urllib.request,urllib.parse
version,name,destination,offline=sys.argv[1:]
if not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9._-]{0,159}',name)or'..'in name:raise SystemExit('Unsafe release asset name.')
limit=1024*1024 if name in ('release-signing-public.pem','release-manifest.json','release-manifest.sig','release-manifest.py','SHA256SUMS')else 4*1024**3

def approved(url):
    value=urllib.parse.urlsplit(url)
    if value.scheme!='https'or value.hostname not in ('github.com','release-assets.githubusercontent.com','objects.githubusercontent.com')or value.username or value.password or value.port not in (None,443):raise ValueError('Unapproved release origin.')
class Redirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self,request,response,code,message,headers,url):
        approved(url);return super().redirect_request(request,response,code,message,headers,url)
source=None
try:
    if offline:
        root=pathlib.Path(offline)
        if not root.is_absolute()or root.resolve()!=root or not root.is_dir():raise ValueError('Local release directory must be absolute, physical and readable.')
        # Traverse from a held directory descriptor; no followed source links.
        directory=os.open(root,os.O_RDONLY|os.O_DIRECTORY|os.O_NOFOLLOW)
        try:fd=os.open(name,os.O_RDONLY|os.O_NOFOLLOW,dir_fd=directory)
        finally:os.close(directory)
        info=os.fstat(fd)
        if not stat.S_ISREG(info.st_mode)or info.st_nlink!=1 or not 0<info.st_size<=limit:
            os.close(fd);raise ValueError('Local release asset must be a bounded unlinked regular file.')
        source=os.fdopen(fd,'rb')
    else:
        url=f'https://github.com/troainc/Bifrost-Server-Manager-Public/releases/download/{version}/{name}';approved(url)
        source=urllib.request.build_opener(Redirect()).open(url,timeout=30)
    output=os.open(destination,os.O_WRONLY|os.O_CREAT|os.O_EXCL|os.O_NOFOLLOW,0o600)
    with os.fdopen(output,'wb')as target:
        total=0
        while True:
            block=source.read(min(1024*1024,limit-total+1))
            if not block:break
            total+=len(block)
            if total>limit:raise ValueError('Release asset exceeds its bound.')
            target.write(block)
        if not total:raise ValueError('Release asset is empty.')
except (OSError,ValueError)as error:
    raise SystemExit('Release asset unavailable or unsafe; no alternate source was used: '+str(error))
finally:
    if source is not None:source.close()
RELEASE_ASSET_PY
}
verify_signed_release(){
  local target="$1" local_name="$2" asset_name="${3:-$2}" name
  for name in release-signing-public.pem release-manifest.json release-manifest.sig release-manifest.py; do
    fetch_release_asset "$name" "$target/$name" || fail 'Signed release metadata is unavailable.'
  done
  local actual_signer
  actual_signer=$(openssl pkey -pubin -in "$target/release-signing-public.pem" -outform DER | openssl dgst -sha256 -r | cut -d ' ' -f 1)
  [[ "$actual_signer" == "$RELEASE_SIGNER_SPKI_SHA256" ]] || fail 'Release signing identity does not match the pinned publisher.'
  openssl pkeyutl -verify -pubin -inkey "$target/release-signing-public.pem" -rawin -in "$target/release-manifest.json" -sigfile "$target/release-manifest.sig" >/dev/null 2>&1 || fail 'Release statement signature is invalid.'
  # Authenticate the verifier itself before executing any downloaded Python.
  python3 - "$target" <<'SIGNED_VERIFIER_PY'
import hashlib,json,pathlib,sys
root=pathlib.Path(sys.argv[1]);manifest=json.loads((root/'release-manifest.json').read_text())
records=[item for item in manifest['artifacts']if item['name']=='release-manifest.py']
if len(records)!=1:raise SystemExit('Signed verifier record missing or duplicated.')
path=root/'release-manifest.py';data=path.read_bytes()
if len(data)!=records[0]['size']or hashlib.sha256(data).hexdigest()!=records[0]['sha256']:raise SystemExit('Signed verifier bytes do not match.')
SIGNED_VERIFIER_PY
  [[ $? -eq 0 ]] || fail 'Release verifier integrity failed.'
  python3 "$target/release-manifest.py" --manifest "$target/release-manifest.json" --signature "$target/release-manifest.sig" --public-key "$target/release-signing-public.pem" --expected-signer "$RELEASE_SIGNER_SPKI_SHA256" --version "$VERSION" --asset "$asset_name=$target/$local_name" || fail 'Signed release verification failed.'
}
verify_local_release(){
  [[ $# -eq 1 && -n "$1" ]] || fail 'Pass one absolute local release directory.'
  command -v python3 >/dev/null && command -v openssl >/dev/null || fail 'Verification requires Python 3 and OpenSSL.'
  local stage status=0
  stage=$(mktemp -d)
  (
    export BIFROST_RELEASE_DIRECTORY="$1"
    fetch_release_asset install.sh "$stage/install.sh" || exit 1
    verify_signed_release "$stage" install.sh
    python3 -B - "$stage" "$BIFROST_RELEASE_DIRECTORY" "$RELEASE_SIGNER_SPKI_SHA256" "$VERSION" <<'VERIFY_LOCAL_RELEASE_PY'
import importlib.util,json,pathlib,sys
stage,assets=map(pathlib.Path,sys.argv[1:3])
spec=importlib.util.spec_from_file_location('verified_release',stage/'release-manifest.py');module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
statement=json.loads((stage/'release-manifest.json').read_text())
result=module.verify(stage/'release-manifest.json',stage/'release-manifest.sig',stage/'release-signing-public.pem',sys.argv[3],sys.argv[4],{item['name']:assets/item['name']for item in statement['artifacts']})
print('PASS all signed local artifact hashes; private source '+result['privateSourceSha']+'; public source '+result['publicSourceSha'])
print('Verification only: no account, service, database, installation or publication was changed.')
VERIFY_LOCAL_RELEASE_PY
  ) || status=$?
  # Only fixed-name public metadata copied into this function's own mktemp tree.
  rm -f -- "$stage/install.sh" "$stage/release-signing-public.pem" "$stage/release-manifest.json" "$stage/release-manifest.sig" "$stage/release-manifest.py"
  rmdir -- "$stage"
  return "$status"
}
# END SIGNED_RELEASE_BOOTSTRAP
# Matched testing release updater; immutable source + digest.
INSTALL_DIR="${BIFROST_INSTALL_DIR:-$HOME/.local/share/bifrost}"
# Terminal presentation: readable without color, animation, or a wide terminal.
UI_RESET='' UI_BLUE='' UI_GREEN='' UI_GOLD='' UI_DIM='' UI_BOLD=''
if [[ -t 1 && -z "${NO_COLOR:-}" && "${TERM:-dumb}" != dumb ]]; then
  UI_RESET=$'\033[0m'; UI_BLUE=$'\033[38;5;81m'; UI_GREEN=$'\033[38;5;114m'
  UI_GOLD=$'\033[38;5;221m'; UI_DIM=$'\033[2m'; UI_BOLD=$'\033[1m'
fi
ui_rule(){ printf '%s%s%s\n' "$UI_DIM" '------------------------------------------------------------' "$UI_RESET"; }
ui_banner(){
  printf '\n'; ui_rule
  printf '  %s%sT R O A   /   B I F R O S T%s\n' "$UI_BLUE" "$UI_BOLD" "$UI_RESET"
  printf '  SERVER MANAGER  %s|  Linux %s%s\n' "$UI_DIM" "$VERSION" "$UI_RESET"
  printf '  %sServers bridge worlds.%s\n' "$UI_DIM" "$UI_RESET"
  ui_rule
}
ui_step(){ printf '\n%s%s  %s%s\n' "$UI_GOLD" "$UI_BOLD" "$1" "$UI_RESET"; [[ -z "${2:-}" ]] || printf '  %s%s%s\n' "$UI_DIM" "$2" "$UI_RESET"; ui_rule; }
ui_ok(){ printf '  %s[OK]%s %s\n' "$UI_GREEN" "$UI_RESET" "$*"; }
run_task(){
  local label="$1" log status; shift
  log=$(mktemp /tmp/bifrost-task.XXXXXX)
  printf '  %s[WORK]%s %s\n' "$UI_BLUE" "$UI_RESET" "$label"
  if "$@" >"$log" 2>&1; then
    rm -f "$log"; ui_ok "$label"
  else
    status=$?; printf '\n  %s[FAILED]%s %s\n' "$UI_GOLD" "$UI_RESET" "$label" >&2
    tail -n 25 "$log" >&2
    printf '\n  Full diagnostic log: %s\n' "$log" >&2
    return "$status"
  fi
}

fail() { printf '\nBifrost: %s\n' "$*" >&2; exit 1; }
fetch() {
  if command -v curl >/dev/null; then curl --proto '=https' --proto-redir '=https' --connect-timeout 15 --max-time 300 -fL --progress-bar --retry 3 "$1" -o "$2";
  elif command -v wget >/dev/null; then wget --quiet --show-progress --output-document="$2" "$1";
  else fail 'This VM needs wget or curl.'; fi
}
# Fresh supported VMs only. Never replace an operator's existing container stack.
prepare_docker_packages() (
  local home="$1" os suite answer path scratch fingerprint source key
  if command -v dockerd-rootless-setuptool.sh >/dev/null ||
     [[ -x "$home/bin/dockerd-rootless-setuptool.sh" || -x "$home/.local/bin/dockerd-rootless-setuptool.sh" ]]; then
    return 0
  fi
  os=$(. /etc/os-release; printf '%s' "$ID")
  suite=$(. /etc/os-release; printf '%s' "$VERSION_CODENAME")
  case "$os:$suite:$(dpkg --print-architecture)" in
    debian:bookworm:amd64|ubuntu:noble:amd64) ;;
    *) fail 'Automatic Docker setup needs Debian 12 or Ubuntu 24.04 on amd64. Provision rootless Docker and Compose first.' ;;
  esac
  for path in docker dockerd docker-compose containerd runc podman; do
    if command -v "$path" >/dev/null; then fail "Existing $path detected. Keep this runtime and have the administrator provide rootless Docker and Compose."; fi
  done
  for path in /var/lib/docker /var/lib/containerd /etc/docker /run/docker.sock "$home/.local/share/docker" "$home/.local/share/bifrost" "$home/bin/docker" "$home/.local/bin/docker"; do
    [[ ! -e "$path" && ! -L "$path" ]] || fail "Existing data at $path. No runtime changes made. Check the existing installation."
  done
  source=/etc/apt/sources.list.d/bifrost-docker.sources
  key=/etc/apt/keyrings/bifrost-docker.asc
  for path in /etc/apt/sources.list /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources; do
    if [[ "$path" != "$source" && -f "$path" ]] && grep -Fq 'download.docker.com' "$path"; then
      fail "Docker already has a package source at $path. Ask your administrator to complete the rootless Docker installation."
    fi
  done
  printf '\nBifrost needs rootless Docker and Compose on this dedicated VM.\n'
  printf 'Add Docker’s signed %s package source, install Docker Engine, rootless tools and Compose, and keep the system Docker service and socket masked.\n' "$suite"
  printf 'The panel runs as bifrost. No user is added to the docker group.\n'
  read -r -p 'Install Docker and Compose on this VM? [y/N] ' answer </dev/tty || fail 'No Docker setup choice received.'
  [[ "$answer" == y || "$answer" == Y ]] || fail 'Docker setup declined. Install rootless Docker and Compose before retrying.'
  run_task 'Prepare package verification' env DEBIAN_FRONTEND=noninteractive apt-get -q --no-remove install -y gpg slirp4netns fuse-overlayfs
  scratch=$(mktemp -d)
  trap 'rm -rf -- "$scratch"' EXIT
  curl --proto '=https' -fsS --connect-timeout 15 --max-time 90 --retry 3 --max-filesize 65536 "https://download.docker.com/linux/$os/gpg" -o "$scratch/key"
  fingerprint=$(gpg --homedir "$scratch" --batch --show-keys --with-colons "$scratch/key" | awk -F: '$1=="pub"{p=1;next} p && $1=="fpr"{print $10;p=0}')
  [[ "$fingerprint" == 9DC858229FC7DD38854AE2D88D81803C0EBFCD88 ]] || fail 'Unexpected Docker signing key. The package source was not added.'
  printf '%s\n' 'Types: deb' "URIs: https://download.docker.com/linux/$os" "Suites: $suite" 'Components: stable' 'Architectures: amd64' "Signed-By: $key" >"$scratch/source"
  for path in "$key" "$source"; do
    local input="$scratch/key"
    if [[ "$path" == "$source" ]]; then input="$scratch/source"; fi
    [[ ! -L "$path" ]] || fail "Refusing a link at $path."
    if [[ -e "$path" ]]; then
      cmp -s "$input" "$path" || fail "Existing $path differs. Review the source before retrying."
    else
      install -m 0644 "$input" "$path"
    fi
  done
  run_task 'Verify Docker package index' apt-get -q -o APT::Update::Error-Mode=any update
  systemctl mask docker.service docker.socket
  run_task 'Install Docker and Compose for rootless use' env DEBIAN_FRONTEND=noninteractive apt-get -q --no-remove -o DPkg::Lock::Timeout=600 install -y docker-ce docker-ce-cli containerd.io docker-ce-rootless-extras docker-compose-plugin
  for path in docker.service docker.socket; do
    [[ "$(systemctl is-enabled "$path" || true)" == masked ]] && ! systemctl is-active --quiet "$path" || fail "Check $path. System Docker must remain inactive."
  done
  command -v dockerd-rootless-setuptool.sh >/dev/null && docker compose version || fail 'Docker setup incomplete. Check the package installation before retrying.'
)

bootstrap_prerequisites() {
  export PATH="$HOME/.local/bin:$HOME/bin:$PATH:/usr/sbin:/sbin"
  local account uid tool file missing=()
  account=$(id -un); uid=$(id -u)
  for tool in newuidmap newgidmap; do command -v "$tool" >/dev/null || missing+=("$tool (host uidmap package)"); done
  for file in /etc/subuid /etc/subgid; do
    awk -F: -v name="$account" -v uid="$uid" '($1==name || $1==uid) && $3>=65536 {found=1} END {exit !found}' "$file" 2>/dev/null || missing+=("$file: at least 65536 subordinate IDs for $account")
  done
  if [[ -r /proc/sys/kernel/unprivileged_userns_clone && $(cat /proc/sys/kernel/unprivileged_userns_clone) != 1 ]]; then missing+=('unprivileged user namespaces enabled in the VM'); fi
  if ((${#missing[@]})); then
    printf '\nThis VM is missing host-level rootless prerequisites:\n' >&2
    printf '  - %s\n' "${missing[@]}" >&2
    fail 'These permissions must be provisioned in the VM image by its administrator. Bifrost cannot create them as a non-root user. A reviewed rootless Docker and Compose installation must also be provisioned for this account.'
  fi
  local runtime="$HOME/.local/share/bifrost-prerequisites" packages=()
  command -v python3 >/dev/null || packages+=(python3)
  command -v openssl >/dev/null || packages+=(openssl)
  command -v iptables >/dev/null || packages+=(iptables)
  if ((${#packages[@]})); then
    command -v apt-get >/dev/null && command -v dpkg-deb >/dev/null || fail 'Automatic user-local prerequisites currently require Debian or Ubuntu.'
    mkdir -p "$runtime/packages" "$runtime/root" "$HOME/.local/bin"
    # Download distribution dependencies without installing system packages or elevating privileges.
    local dependencies=()
    mapfile -t dependencies < <(apt-cache depends --recurse --no-recommends --no-suggests --no-conflicts --no-breaks --no-replaces --no-enhances "${packages[@]}" | sed -n '/^[a-zA-Z0-9][a-zA-Z0-9+.:_-]*$/p' | sort -u)
    ((${#dependencies[@]})) || fail 'No package metadata. The VM image needs populated APT package indexes.'
    (cd "$runtime/packages" && apt-get download "${dependencies[@]}") || fail 'Could not download user-local prerequisites from the VM package sources.'
    for file in "$runtime/packages"/*.deb; do dpkg-deb -x "$file" "$runtime/root"; done
    for tool in python3 openssl; do
      if ! command -v "$tool" >/dev/null; then
        printf '#!/usr/bin/env bash\nexport LD_LIBRARY_PATH=%q\n' "$runtime/root/usr/lib/x86_64-linux-gnu:$runtime/root/lib/x86_64-linux-gnu" > "$HOME/.local/bin/$tool"
        [[ "$tool" != python3 ]] || printf 'export PYTHONHOME=%q\n' "$runtime/root/usr" >> "$HOME/.local/bin/$tool"
        printf 'exec %q "$@"\n' "$runtime/root/usr/bin/$tool" >> "$HOME/.local/bin/$tool"
        chmod 0700 "$HOME/.local/bin/$tool"
      fi
    done
    if ! command -v iptables >/dev/null; then
      for tool in iptables ip6tables; do
        printf '#!/usr/bin/env bash\nexport LD_LIBRARY_PATH=%q\nexec -a %q %q "$@"\n' "$runtime/root/usr/lib/x86_64-linux-gnu:$runtime/root/lib/x86_64-linux-gnu" "$tool-nft" "$runtime/root/usr/sbin/xtables-nft-multi" > "$HOME/.local/bin/$tool"
        chmod 0700 "$HOME/.local/bin/$tool"
      done
    fi
    hash -r
  fi
  python3 --version >/dev/null && openssl version >/dev/null && iptables --version >/dev/null || fail 'User-local prerequisite startup failed.'
  command -v systemctl >/dev/null && systemctl --user show-environment >/dev/null 2>&1 || fail 'Log in directly via SSH or the VM console as your user; a user systemd session is required.'
  export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$uid}"
  [[ -d "$XDG_RUNTIME_DIR" && -w "$XDG_RUNTIME_DIR" ]] || fail 'Your login session has no writable runtime directory. Log out and log in directly.'
  if ! command -v dockerd-rootless-setuptool.sh >/dev/null; then
    mkdir -p -m 0700 "$HOME/.local/share"
    fail 'Have the VM administrator install independently reviewed rootless Docker and Compose before retrying.'
  fi
  export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/docker.sock"
  if [[ -r /proc/sys/kernel/apparmor_restrict_unprivileged_userns && $(cat /proc/sys/kernel/apparmor_restrict_unprivileged_userns) == 1 ]]; then
    rootlesskit --version >/dev/null || fail 'Ubuntu restricts this rootlesskit path. Rerun the administrator bootstrap to prepare its path-specific AppArmor profile; do not disable AppArmor.'
  fi
  if ! docker info >/dev/null 2>&1; then
    dockerd-rootless-setuptool.sh install
    systemctl --user start docker
  fi
  for attempt in {1..30}; do docker info >/dev/null 2>&1 && break; sleep 1; done
  docker info --format '{{json .SecurityOptions}}' | grep -qi rootless || fail 'Docker is not running rootless.'
  if ! docker compose version >/dev/null 2>&1; then
    fail 'Provision an independently reviewed, patched Docker Compose plugin for this account before continuing. Automatic Compose download is paused by prerequisite security review. Existing runtimes and data were not replaced. See Docs/Prerequisite-Security-Review.md.'
  fi
  mkdir -p "$HOME/.config/bifrost"
  printf 'export PATH="$HOME/.local/bin:$HOME/bin:$PATH"\nexport DOCKER_HOST="unix:///run/user/%s/docker.sock"\n' "$uid" > "$HOME/.config/bifrost/environment.sh"
  grep -qF '.config/bifrost/environment.sh' "$HOME/.profile" 2>/dev/null || printf '\n. "$HOME/.config/bifrost/environment.sh"\n' >> "$HOME/.profile"
  printf 'Prerequisites ready: user-local tools, rootless Docker and Compose.\n'
  if [[ $(loginctl show-user "$uid" -p Linger --value 2>/dev/null || true) != yes ]]; then
    printf '\nNote: this VM does not enable user lingering. The panel may stop after logout and will start at your next login. Provision user lingering in the VM image for unattended operation.\n'
  fi
}

prepare_account() {
  [[ $(id -u) -eq 0 ]] || fail 'Account creation requires a VM administrator: run bash install.sh --prepare-account from an administrator root shell.'
  command -v useradd >/dev/null || fail 'The VM image needs the useradd utility.'
  if ! id bifrost >/dev/null 2>&1; then
    useradd --create-home --user-group --shell /bin/bash --comment 'TROA Bifrost Server Manager' bifrost
    printf 'Created bifrost with a locked password and a private primary group.\n'
  fi
  [[ $(id -u bifrost) -ne 0 ]] || fail 'The existing bifrost account has UID 0. Refusing to use it.'
  local group
  for group in $(id -nG bifrost | tr ' ' '\n'); do
    case "$group" in sudo|wheel|docker|lxd|incus-admin) fail "Existing bifrost account belongs to privileged group $group. Remove that membership before continuing.";; esac
  done
  if command -v sudo >/dev/null; then
    command -v visudo >/dev/null || fail 'sudo is present but visudo is missing; cannot validate the service account policy.'
    [[ -d /etc/sudoers.d ]] || fail 'sudo policy include directory is missing.'
    local policy_tmp policy_listing
    policy_tmp=$(mktemp /etc/sudoers.d/.bifrost-policy.XXXXXX)
    printf 'bifrost ALL=(ALL:ALL) !ALL\n' > "$policy_tmp"
    chmod 0440 "$policy_tmp"
    visudo -cf "$policy_tmp" >/dev/null || { rm -f "$policy_tmp"; fail 'Invalid bifrost sudo denial policy.'; }
    [[ ! -L /etc/sudoers.d/zz-bifrost-deny ]] || { rm -f "$policy_tmp"; fail 'Refusing a symlink at the bifrost sudo policy path.'; }
    mv -f "$policy_tmp" /etc/sudoers.d/zz-bifrost-deny
    visudo -c >/dev/null || fail 'The VM sudo configuration did not validate.'
    policy_listing=$(LC_ALL=C sudo -l -U bifrost 2>&1 || true)
    # sudo -l can succeed for a denied account. Inspect command entries, not its exit code.
    if printf '%s\n' "$policy_listing" | awk '/^[[:space:]]*\(/ {sub(/^[[:space:]]*\([^)]*\)[[:space:]]*/, ""); if ($0 != "!ALL") grant=1} END {exit !grant}'; then
      fail 'Another sudo policy entry grants bifrost commands. Remove that conflicting grant before continuing.'
    fi
  fi
  local account_home
  account_home=$(getent passwd bifrost | cut -d: -f6)
  [[ -d "$account_home" && $(stat -c %u "$account_home") -eq $(id -u bifrost) ]] || fail 'The bifrost home directory is missing or owned by another account.'
  chmod 0700 "$account_home"
  command -v loginctl >/dev/null && loginctl enable-linger bifrost || fail 'Could not enable the bifrost user service at boot.'
  printf '\nAccount ready: bifrost. No sudo/wheel membership or sudo policy grant found.\n'
  printf 'The application runs as bifrost; no password or SSH login is needed for this service account.\n'
}
assert_service_account() {
  [[ $(id -un) == bifrost && $(id -u) -ne 0 ]] || fail 'Run the application installer as bifrost. A VM administrator first runs bash install.sh --prepare-account, then sets its password with passwd bifrost. Log in directly as bifrost.'
  local group
  for group in $(id -nG | tr ' ' '\n'); do
    case "$group" in sudo|wheel|docker|lxd|incus-admin) fail "bifrost has privileged group membership: $group. Remove it before installing.";; esac
  done
  if command -v sudo >/dev/null; then
    local policy_listing
    policy_listing=$(LC_ALL=C sudo -n -l 2>&1 || true)
    if printf '%s\n' "$policy_listing" | awk '/^[[:space:]]*\(/ {sub(/^[[:space:]]*\([^)]*\)[[:space:]]*/, ""); if ($0 != "!ALL") grant=1} END {exit !grant}'; then
      fail 'bifrost has a sudo policy grant. Remove it before installing.'
    fi
  fi
}

verify_matched_host_checksum() {
  python3 - "$1" <<'MATCHED_HOST_CHECKSUM_PY'
import hashlib,pathlib,re,sys
root=pathlib.Path(sys.argv[1])
data=(root/'SHA256SUMS').read_bytes()
if not 0<len(data)<=1048576:raise SystemExit('Invalid Host checksum inventory size.')
records=[]
for line in data.split(b'\n'):
    if line.endswith(b'\r'):line=line[:-1]
    match=re.fullmatch(rb'([a-f0-9]{64})  bifrost-linux-host-agent\.zip',line)
    if match:records.append(match.group(1).decode('ascii'))
if len(records)!=1:raise SystemExit('Expected exactly one matched Host checksum record.')
digest=hashlib.sha256()
with (root/'host.zip').open('rb') as source:
    for block in iter(lambda:source.read(1048576),b''):digest.update(block)
if digest.hexdigest()!=records[0]:raise SystemExit('Matched Host package checksum differs.')
print('Verified matched Host package checksum.')
MATCHED_HOST_CHECKSUM_PY
}

prepare_automatic_instance_host() (
  [[ $(id -u) -eq 0 ]] || fail 'Local Host preparation requires the initial VM administrator.'
  # A non-login su session can retain the ordinary user's PATH. Both fresh
  # preparation and recovery need administrator tools such as visudo/useradd.
  export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
  # Service accounts must not inherit the invoking administrator's private
  # home as their working directory. All preparation paths below are absolute.
  cd / || fail 'Cannot select a safe local Host preparation directory.'
  local game=bifrost-games game_home game_uid panel_home panel_uid stage package_root digest node_root
  local enrolled=false config host_setup_lock
  local -a as_game
  exec {host_setup_lock}>/run/bifrost-local-host-setup.lock
  flock -n "$host_setup_lock" || fail 'Another local Host setup or upgrade is already running.'
  panel_home=$(getent passwd bifrost | cut -d: -f6); panel_uid=$(id -u bifrost)
  if [[ ${BIFROST_PREJOIN_UPGRADE:-0} == 1 ]]; then id "$game" >/dev/null 2>&1 || fail 'The Instance has no prepared local Host.'; fi
  if ! id "$game" >/dev/null 2>&1; then useradd --create-home --user-group --shell /usr/sbin/nologin --comment 'Bifrost isolated game Host' "$game"; fi
  game_uid=$(id -u "$game"); game_home=$(getent passwd "$game" | cut -d: -f6)
  [[ "$game_uid" -ne 0 && "$game_uid" -ne "$panel_uid" && "$game_home" == /home/bifrost-games && -d "$game_home" && ! -L "$game_home" && $(stat -c %u "$game_home") -eq "$game_uid" ]] || fail 'Unsafe game-service account; preserving existing state.'
  config="$game_home/.config/bifrost-host-agent/host-agent.json"
  as_game=(runuser -u "$game" -- env -i HOME="$game_home" USER="$game" PATH=/usr/bin:/bin XDG_RUNTIME_DIR="/run/user/$game_uid" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$game_uid/bus")
  if [[ ${BIFROST_PREJOIN_UPGRADE:-0} == 1 && ( -e "$config" || -L "$config" ) ]]; then
    "${as_game[@]}" test -f "$config" && "${as_game[@]}" test ! -L "$config" || fail 'The enrolled local Host configuration requires operator review.'
    enrolled=true
  fi
  for group in $(id -nG "$game" | tr ' ' '\n'); do case "$group" in sudo|wheel|docker|lxd|incus-admin) fail 'The game-service account has privileged group membership.';; esac; done
  if [[ $enrolled == false ]]; then
    if command -v sudo >/dev/null; then
      command -v visudo >/dev/null || fail 'sudo is present but visudo is missing; cannot validate the game-service account policy.'
      [[ ! -L /etc/sudoers.d/zz-bifrost-games-deny ]] || fail 'Unsafe game sudo policy.'
      printf 'bifrost-games ALL=(ALL:ALL) !ALL\n' > /etc/sudoers.d/zz-bifrost-games-deny
      chmod 0440 /etc/sudoers.d/zz-bifrost-games-deny
      visudo -c >/dev/null || fail 'Invalid game-account sudo policy.'
      if LC_ALL=C sudo -l -U "$game" 2>&1 | awk '/^[[:space:]]*\(/ {sub(/^[[:space:]]*\([^)]*\)[[:space:]]*/, ""); if ($0 != "!ALL") grant=1} END {exit !grant}'; then fail 'Another sudo policy grants the game account commands.'; fi
    fi
    chmod 0700 "$game_home"
    for existing_state in "$game_home/.config/bifrost-host-agent/host-agent.json" "$game_home/.local/state/bifrost-host-agent/instance-join.json" "$game_home/.local/state/bifrost-host-agent/host.token" "$game_home/.local/state/bifrost-host-agent/job-ledger.json"; do
      [[ ! -e "$existing_state" && ! -L "$existing_state" ]] || fail 'An existing game Host requires recovery or handover; it will not be overwritten.'
    done
    grep -q "^$game:" /etc/subuid && grep -q "^$game:" /etc/subgid || fail 'The game account requires subordinate UID/GID ranges for rootless Podman.'
    run_task 'Install local game Host prerequisites' env DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=600 -q install -y podman slirp4netns fuse-overlayfs xz-utils
    loginctl enable-linger "$game"
    systemctl start "user@$game_uid.service"
  fi
  [[ -S "/run/user/$game_uid/bus" ]] || fail 'Game-account user session failed to start.'
  node_root=/opt/bifrost-node-v24.22.3
  stage=$(mktemp -d /tmp/bifrost-auto-host.XXXXXX)
  trap '[[ "$stage" == /tmp/bifrost-auto-host.* && -d "$stage" && ! -L "$stage" && $(stat -c %u "$stage") -eq 0 ]] && rm -rf -- "$stage" || true' EXIT
  chmod 0755 "$stage"
  if [[ ! -e "$node_root" ]]; then
    [[ $enrolled == false ]] || fail 'The enrolled local Host runtime is missing.'
    fetch 'https://nodejs.org/dist/v24.22.3/node-v24.22.3-linux-x64.tar.xz' "$stage/node.tar.xz"
    (cd "$stage" && printf '%s  node.tar.xz\n' '4f2b175a6d53a5c617a80dba2676238a0688cef28c6da4eba35c7d844e66fcfb' | sha256sum --check --status) || fail 'Pinned Node runtime checksum failed.'
    install -d -m 0755 -o root -g root "$node_root"
    tar -xJf "$stage/node.tar.xz" -C "$node_root" --strip-components=1 --no-same-owner
    chmod -R go-w "$node_root"
  fi
  python3 - "$node_root" <<'NODE_RUNTIME_PY'
import os,pathlib,stat,sys
root=pathlib.Path(sys.argv[1])
if root.resolve()!=root or root.is_symlink():raise SystemExit('Unsafe pinned Node runtime root.')
for path in [root,*root.rglob('*')]:
    info=path.lstat()
    if info.st_uid!=0 or (not path.is_symlink() and info.st_mode&0o022):raise SystemExit('Pinned Node runtime must be root-owned and protected from service-account writes.')
    if path.is_symlink() and not path.resolve().is_relative_to(root):raise SystemExit('Pinned Node runtime link escapes its root.')
NODE_RUNTIME_PY
  "$node_root/bin/node" -e 'if(process.versions.node!=="24.22.3")process.exit(1)' || fail 'Pinned Node runtime identity mismatch.'
  fetch_release_asset "bifrost-linux-host-agent.zip" "$stage/host.zip"
  fetch_release_asset "SHA256SUMS" "$stage/SHA256SUMS"
  verify_signed_release "$stage" host.zip bifrost-linux-host-agent.zip
  verify_matched_host_checksum "$stage" || fail 'Matched Host package checksum failed.'
  digest=$(sha256sum "$stage/host.zip" | awk '{print $1}')
  chmod 0644 "$stage/host.zip"
  package_root="$game_home/.local/opt/bifrost-host-agent-$digest"
  runuser -u "$game" -- mkdir -p -m 0700 "$game_home/.local/opt" "$game_home/.config/systemd/user" "$game_home/.config/bifrost-host-agent"
  runuser -u "$game" -- python3 - "$stage/host.zip" "$package_root" <<'AUTO_HOST_ZIP_PY'
import os,pathlib,stat,sys,zipfile,tempfile,hashlib
def stream_sha256(stream):
    digest=hashlib.sha256()
    for chunk in iter(lambda:stream.read(1024*1024),b''):digest.update(chunk)
    return digest.digest()
archive,destination=sys.argv[1:]
final=pathlib.Path(destination)
if final.parent.resolve()!=final.parent or final.is_symlink():raise SystemExit("Unsafe Host package destination.")
existing=final.exists()
root=final.resolve(strict=True) if existing else pathlib.Path(tempfile.mkdtemp(prefix=".bifrost-package-",dir=final.parent));seen=set();total=0
with zipfile.ZipFile(archive) as source:
    entries=source.infolist()
    if not entries or len(entries)>10000:raise SystemExit('Invalid Host Agent package entry count.')
    for entry in entries:
        name=entry.filename;path=pathlib.PurePosixPath(name);mode=entry.external_attr>>16;kind=stat.S_IFMT(mode)
        if not name or name.startswith('/') or '\\' in name or ':' in name or any(part in ('','.','..') for part in name.rstrip('/').split('/')):raise SystemExit('Unsafe Host Agent package path.')
        if name.casefold() in seen:raise SystemExit('Duplicate Host Agent package path.')
        seen.add(name.casefold())
        if kind not in (0,stat.S_IFREG,stat.S_IFDIR):raise SystemExit('Host Agent package contains a link or special file.')
        total+=entry.file_size
        if entry.file_size>512*1024*1024 or total>1024*1024*1024:raise SystemExit('Host Agent package exceeds its extraction limit.')
    for entry in entries:
        target=root.joinpath(*pathlib.PurePosixPath(entry.filename).parts)
        if os.path.commonpath((str(root),str(target.resolve(strict=False))))!=str(root):raise SystemExit('Host Agent package path escapes its staging directory.')
        if existing:
            if target.is_symlink() or target.resolve()!=target:raise SystemExit('Unsafe retained Host package file.')
            if entry.is_dir():
                if not target.is_dir():raise SystemExit('Incomplete retained Host package.')
                continue
            if not target.is_file() or target.stat().st_uid!=os.getuid() or target.stat().st_nlink!=1 or target.stat().st_size!=entry.file_size:raise SystemExit('Invalid retained Host package.')
            with target.open('rb') as current,source.open(entry) as expected:
                if stream_sha256(current)!=stream_sha256(expected):raise SystemExit('Retained Host package differs; it was preserved.')
            continue
        if entry.is_dir():target.mkdir(mode=0o700,parents=True,exist_ok=True);continue
        target.parent.mkdir(mode=0o700,parents=True,exist_ok=True)
        fd=os.open(target,os.O_WRONLY|os.O_CREAT|os.O_EXCL|getattr(os,'O_NOFOLLOW',0),0o600)
        with os.fdopen(fd,'wb') as out,source.open(entry) as inp:
            while True:
                chunk=inp.read(1024*1024)
                if not chunk:break
                out.write(chunk)
            out.flush();os.fsync(out.fileno())
if not existing:os.rename(root,final)
AUTO_HOST_ZIP_PY
  [[ -f "$package_root/dist/automatic-instance-setup.js" && -f "$package_root/dist/main.js" ]] || fail 'The matched release does not contain automatic Instance setup.'
  if [[ $enrolled == false ]]; then
    python3 - "$panel_home/.local/share/bifrost" "$panel_uid" "$game_home" "$game_uid" <<'AUTO_HOST_CONFIG_PY'
import pathlib,os,json,secrets,stat,sys,urllib.parse,subprocess
panel=pathlib.Path(sys.argv[1]);uid=int(sys.argv[2]);game=pathlib.Path(sys.argv[3]);gameuid=int(sys.argv[4])
def safe(path,owner,limit):
    if path.is_symlink() or path.resolve()!=path or not path.is_file():raise SystemExit('Unsafe local Host setup input.')
    fd=os.open(path,os.O_RDONLY|os.O_NOFOLLOW)
    with os.fdopen(fd,'rb') as f:
        info=os.fstat(f.fileno())
        if info.st_uid!=owner or info.st_nlink!=1 or info.st_size>limit:raise SystemExit('Invalid local Host setup input.')
        return f.read(limit+1)
values=dict(line.split('=',1) for line in safe(panel/'.env',uid,65536).decode().splitlines() if '=' in line and not line.startswith('#'))
url=values.get('BIFROST_PUBLIC_URL','');parsed=urllib.parse.urlsplit(url)
if values.get('BIFROST_NODE_ROLE')!='instance' or parsed.scheme!='https' or not parsed.hostname or parsed.username or parsed.password or parsed.path or parsed.query or parsed.fragment:raise SystemExit('Use the fresh Instance HTTPS origin.')
cert=safe(panel/'secrets/panel-cert.pem',uid,32768).decode()
if 'PRIVATE KEY' in cert or 'BEGIN CERTIFICATE' not in cert:raise SystemExit('Use only the installer-provisioned public certificate.')
secret=panel/'secrets/local-host-bootstrap.json'
old=json.loads(safe(secret,uid,1024))
bootstrap=game/'.config/bifrost-host-agent/local-bootstrap.json'
if bootstrap.parent.resolve()!=bootstrap.parent:raise SystemExit('Unsafe game bootstrap directory.')
existing=json.loads(safe(bootstrap,gameuid,32768)) if bootstrap.exists() else None
if existing:
    if stat.S_IMODE(bootstrap.stat().st_mode)!=0o600 or existing.get('version')!=1 or existing.get('local')!=url or existing.get('certificate')!=cert or existing.get('enableReviewedCatalog') is not True:raise SystemExit('Retained bootstrap differs; it was preserved.')
    token=existing.get('token','')
    if len(token)!=64 or not all(c.isascii() and (c.isalnum() or c in '_-') for c in token):raise SystemExit('Invalid retained bootstrap capability.')
else:
    if old!={'enabled':False}:raise SystemExit('Existing panel capability has no matching game-account bootstrap; preserve and reconcile it.')
    token=secrets.token_urlsafe(48)
if old not in ({'enabled':False},{'enabled':True,'token':token}):raise SystemExit('Existing bootstrap capabilities differ; both were preserved.')
# All filesystem writes in service-account trees execute as their non-root owner.
writer="""import os,sys,pathlib
p=pathlib.Path(sys.argv[1])
if p.resolve()!=p or p.is_symlink():raise SystemExit('Unsafe bootstrap secret.')
flags=os.O_WRONLY|os.O_NOFOLLOW|(os.O_TRUNC if sys.argv[2]=='panel' else os.O_CREAT|os.O_EXCL)
fd=os.open(p,flags,0o600)
with os.fdopen(fd,'w') as f:
    f.write(sys.stdin.read(32768));f.flush();os.fsync(f.fileno())
os.chmod(p,0o644 if sys.argv[2]=='panel' else 0o600)
"""
if not existing:
    subprocess.run(['/usr/sbin/runuser','-u','bifrost-games','--','/usr/bin/python3','-c',writer,str(bootstrap),'game'],input=json.dumps(dict(version=1,local=url,token=token,certificate=cert,enableReviewedCatalog=True)),text=True,check=True)
if old=={'enabled':False}:
    subprocess.run(['/usr/sbin/runuser','-u','bifrost','--','/usr/bin/python3','-c',writer,str(secret),'panel'],input=json.dumps(dict(enabled=True,token=token)),text=True,check=True)

AUTO_HOST_CONFIG_PY
  fi
  retain_game_unit() {
    runuser -u "$game" -- python3 -c 'import hashlib,os,pathlib,re,stat,sys,tempfile
p=pathlib.Path(sys.argv[1]);data=sys.stdin.buffer.read(8192)
if p.parent.resolve()!=p.parent or p.is_symlink():raise SystemExit("Unsafe user service path.")
upgrade=sys.argv[2]=="1";check=sys.argv[3]=="check"
if p.exists():
    info=p.stat()
    if not stat.S_ISREG(info.st_mode) or info.st_uid!=os.getuid() or info.st_nlink!=1 or info.st_mode&0o077 or info.st_size>8192:raise SystemExit("Unsafe retained user service.")
    old=p.read_bytes()
    if old!=data:
        pattern=rb"/home/bifrost-games/\.local/opt/bifrost-host-agent-[a-f0-9]{64}"
        paths=set(re.findall(pattern,old));new_paths=set(re.findall(pattern,data))
        if not upgrade or len(paths)!=1 or len(new_paths)!=1 or old.replace(next(iter(paths)),next(iter(new_paths)))!=data:raise SystemExit("Existing user service differs; it was preserved.")
        if not check:
            backup=p.with_name(p.name+".prejoin-"+hashlib.sha256(old).hexdigest())
            if backup.exists() or backup.is_symlink():
                info=backup.lstat()
                if not stat.S_ISREG(info.st_mode) or info.st_uid!=os.getuid() or info.st_nlink!=1 or info.st_mode&0o077 or backup.read_bytes()!=old:raise SystemExit("Unsafe retained service backup.")
            else:
                fd=os.open(backup,os.O_WRONLY|os.O_CREAT|os.O_EXCL|os.O_NOFOLLOW,0o600)
                with os.fdopen(fd,"wb") as f:f.write(old);f.flush();os.fsync(f.fileno())
            fd,temporary=tempfile.mkstemp(prefix=".bifrost-unit-",dir=p.parent)
            with os.fdopen(fd,"wb") as f:f.write(data);f.flush();os.fsync(f.fileno())
            os.replace(temporary,p)
else:
    if upgrade:raise SystemExit("A prepared Host upgrade requires both original managed services.")
    if check:sys.exit(0)
    fd=os.open(p,os.O_WRONLY|os.O_CREAT|os.O_EXCL|os.O_NOFOLLOW,0o600)
    with os.fdopen(fd,"wb") as f:f.write(data);f.flush();os.fsync(f.fileno())' "$1" "${BIFROST_PREJOIN_UPGRADE:-0}" "$2"
  }
  cat > "$stage/bifrost-host-agent.service" <<UNIT
[Unit]
Description=Bifrost local game Host Agent
[Service]
ExecStart=$node_root/bin/node $package_root/dist/main.js
Environment=BIFROST_HOST_AGENT_CONFIG=$game_home/.config/bifrost-host-agent/host-agent.json
Restart=on-failure
RestartSec=10
UMask=0077
[Install]
WantedBy=default.target
UNIT
  cat > "$stage/bifrost-instance-setup.service" <<UNIT
[Unit]
Description=Bifrost automatic Instance connection
[Service]
ExecStart=$node_root/bin/node $package_root/dist/automatic-instance-setup.js $game_home/.config/bifrost-host-agent/local-bootstrap.json
WorkingDirectory=$package_root
Restart=on-failure
RestartSec=10
UMask=0077
NoNewPrivileges=true
[Install]
WantedBy=default.target
UNIT
  chmod 0644 "$stage/bifrost-host-agent.service" "$stage/bifrost-instance-setup.service"
  # Check both fixed templates before stopping the worker or changing either
  # unit. A prepared upgrade changes only the matched package path, preserves
  # the previous unit bytes, and never runs a service as root.
  for unit in bifrost-host-agent.service bifrost-instance-setup.service; do retain_game_unit "$game_home/.config/systemd/user/$unit" check < "$stage/$unit"; done
  if [[ $enrolled == true ]]; then
    local unit unit_dir="$game_home/.config/systemd/user" previously_active=false
    local -a units=(bifrost-host-agent.service bifrost-instance-setup.service)
    for unit in "${units[@]}"; do
      [[ $("${as_game[@]}" systemctl --user show "$unit" -p FragmentPath --value) == "$unit_dir/$unit" &&
         -z $("${as_game[@]}" systemctl --user show "$unit" -p DropInPaths --value) ]] ||
        fail 'A local Host service override needs operator review before upgrading.'
    done
    if "${as_game[@]}" systemctl --user is-active --quiet bifrost-instance-setup.service; then
      fail 'Wait for the local Host setup service to finish before upgrading the enrolled Agent.'
    fi
    "${as_game[@]}" "$node_root/bin/node" "$package_root/dist/preflight-upgrade.js" "$config" ||
      fail 'Drain and reconcile local Host jobs before upgrading.'
    for unit in "${units[@]}"; do "${as_game[@]}" cat "$unit_dir/$unit" > "$stage/previous-$unit"; done
    if "${as_game[@]}" systemctl --user is-active --quiet bifrost-host-agent.service; then previously_active=true; fi
    if [[ ${BIFROST_PREJOIN_FOLLOW:-0} == 1 && $previously_active != true ]]; then
      fail 'The enrolled Agent must be running before a panel-managed upgrade.'
    fi
    if [[ ${BIFROST_PREJOIN_FOLLOW:-0} == 1 ]]; then
      if ! "${as_game[@]}" "$node_root/bin/node" "$package_root/dist/preflight-upgrade.js" "$config" --stop-if-idle; then
        if ! "${as_game[@]}" systemctl --user is-active --quiet bifrost-host-agent.service; then
          "${as_game[@]}" systemctl --user start bifrost-host-agent.service ||
            fail 'The previous local Agent could not restart. Review its service log.'
        fi
        fail 'The local Agent is busy or needs review. The watcher will check again.'
      fi
    else
      "${as_game[@]}" systemctl --user stop bifrost-host-agent.service
    fi
    if ! "${as_game[@]}" "$node_root/bin/node" "$package_root/dist/preflight-upgrade.js" "$config"; then
      if [[ $previously_active == true ]]; then "${as_game[@]}" systemctl --user start bifrost-host-agent.service; fi
      fail 'A local Host job started before shutdown. The previous Agent package and profiles were retained.'
    fi
    install_enrolled_units() {
      local unit
      for unit in "${units[@]}"; do
        retain_game_unit "$unit_dir/$unit" write < "$stage/$1$unit" || return 1
      done
      "${as_game[@]}" systemctl --user daemon-reload || return 1
      if [[ $previously_active == true ]]; then
        "${as_game[@]}" systemctl --user start bifrost-host-agent.service || return 1
        sleep 2
        "${as_game[@]}" systemctl --user is-active --quiet bifrost-host-agent.service || return 1
      fi
    }
    if ! install_enrolled_units ''; then
      "${as_game[@]}" systemctl --user stop bifrost-host-agent.service || fail 'Could not stop the candidate Agent. Its original service files were retained.'
      install_enrolled_units previous- || fail 'Could not restore the previous service automatically. The original service files were retained.'
      fail 'The new local Agent failed to start. The previous managed services were restored.'
    fi
    [[ "$stage" == /tmp/bifrost-auto-host.* && $(stat -c %u "$stage") -eq 0 ]] || fail 'Unsafe preparation staging path.'
    rm -rf -- "$stage"
    ui_ok 'Enrolled local Host Agent upgraded. Existing enrollment, game profiles and catalog approvals were preserved.'
    exec {host_setup_lock}>&-
    return
  fi
  if [[ ${BIFROST_PREJOIN_UPGRADE:-0} == 1 ]]; then
    runuser -u "$game" -- env -i HOME="$game_home" USER="$game" PATH=/usr/bin:/bin XDG_RUNTIME_DIR="/run/user/$game_uid" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$game_uid/bus" systemctl --user stop bifrost-instance-setup.service
    for existing_state in "$game_home/.config/bifrost-host-agent/host-agent.json" "$game_home/.local/state/bifrost-host-agent/instance-join.json" "$game_home/.local/state/bifrost-host-agent/host.token" "$game_home/.local/state/bifrost-host-agent/job-ledger.json"; do
      [[ ! -e "$existing_state" && ! -L "$existing_state" ]] || fail 'Host setup advanced while upgrading; existing services and credentials were preserved.'
    done
  fi
  for unit in bifrost-host-agent.service bifrost-instance-setup.service; do retain_game_unit "$game_home/.config/systemd/user/$unit" write < "$stage/$unit"; done
  runuser -u "$game" -- chmod 0600 "$game_home/.config/systemd/user/bifrost-host-agent.service" "$game_home/.config/systemd/user/bifrost-instance-setup.service"
  runuser -u "$game" -- env -i HOME="$game_home" USER="$game" PATH=/usr/bin:/bin XDG_RUNTIME_DIR="/run/user/$game_uid" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$game_uid/bus" podman info --format '{{.Host.Security.Rootless}}' | grep -qx true || fail 'The prepared game account cannot run rootless Podman.'
  runuser -u "$game" -- env -i HOME="$game_home" USER="$game" PATH=/usr/bin:/bin XDG_RUNTIME_DIR="/run/user/$game_uid" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$game_uid/bus" systemctl --user daemon-reload
  runuser -u "$game" -- env -i HOME="$game_home" USER="$game" PATH=/usr/bin:/bin XDG_RUNTIME_DIR="/run/user/$game_uid" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$game_uid/bus" systemctl --user enable --now bifrost-instance-setup.service
  # Exact checked staging tree only; never remove Host state or game storage.
  [[ "$stage" == /tmp/bifrost-auto-host.* && $(stat -c %u "$stage") -eq 0 ]] || fail 'Unsafe preparation staging path.'
  rm -rf -- "$stage"
  exec {host_setup_lock}>&-
  ui_ok 'Local Host prepared. Complete licensing, then choose Set up local Host for independent management, or finish your chosen Controller connection.'
)

# Installed by the VM administrator. The watcher uses the existing signed Host
# upgrade flow and can only request the version of the healthy local panel.
enable_local_agent_updates() {
  local source directory=/usr/lib/bifrost-local-agent-update
  source=$(readlink -f "${BASH_SOURCE[0]}")
  [[ ! -L "$directory" && ! -L "$directory/install.sh" && ! -L "$directory/version" ]] || fail 'Unsafe local updater path.'
  for unit in bifrost-local-agent-update.service bifrost-local-agent-update.timer; do
    [[ ! -L "/etc/systemd/system/$unit" ]] || fail 'Unsafe local updater service path.'
  done
  install -d -o root -g root -m 0755 "$directory"
  install -o root -g root -m 0644 "$source" "$directory/install.sh"
  printf '%s\n' "$VERSION" > "$directory/version"
  chmod 0644 "$directory/version"
  rm -f -- "$directory/retry"
  install -o root -g root -m 0644 /dev/stdin /etc/systemd/system/bifrost-local-agent-update.service <<'UNIT'
[Unit]
Description=Match the local Bifrost Game Host Agent to the running panel
[Service]
Type=oneshot
Environment=HOME=/root
ExecStart=/bin/bash /usr/lib/bifrost-local-agent-update/install.sh --follow-local-panel
TimeoutStartSec=10min
UMask=0077
UNIT
  install -o root -g root -m 0644 /dev/stdin /etc/systemd/system/bifrost-local-agent-update.timer <<'UNIT'
[Unit]
Description=Check the managed local Bifrost Agent after panel updates
[Timer]
OnBootSec=45s
OnUnitInactiveSec=60s
AccuracySec=5s
[Install]
WantedBy=timers.target
UNIT
  systemctl daemon-reload
  systemctl enable --now bifrost-local-agent-update.timer
}

follow_local_panel() {
  [[ $(id -u) -eq 0 ]] || fail 'The local Agent watcher requires its installed system service.'
  export PATH=/usr/sbin:/usr/bin:/sbin:/bin
  unset BIFROST_RELEASE_DIRECTORY DOCKER_HOST DOCKER_CONTEXT DOCKER_CONFIG
  local panel_home panel_uid containers container running target previous timer_lock
  local directory=/usr/lib/bifrost-local-agent-update
  exec {timer_lock}>/run/bifrost-local-agent-update.lock
  flock -n "$timer_lock" || return 0
  [[ -f "$directory/version" && ! -L "$directory/version" ]] || fail 'Missing local Agent version record.'
  previous=$(cat "$directory/version")
  panel_home=$(getent passwd bifrost | cut -d: -f6)
  panel_uid=$(id -u bifrost)
  [[ "$panel_home" == /home/bifrost && "$panel_uid" -ne 0 ]] || fail 'The installed game Host requires the local panel account.'
  [[ -S "/run/user/$panel_uid/docker.sock" ]] || return 0
  local -a panel=(runuser -u bifrost -- env -i HOME="$panel_home" USER=bifrost PATH="$panel_home/.local/bin:/usr/bin:/bin" XDG_RUNTIME_DIR="/run/user/$panel_uid" DOCKER_HOST="unix:///run/user/$panel_uid/docker.sock")
  # Both services must be running the same installer-managed release. Query
  # the local rootless daemon as its owner and never source its environment.
  local service image health release=''
  for service in control-plane web; do
    containers=$(timeout 15s "${panel[@]}" docker ps --filter "label=com.docker.compose.service=$service" \
      --filter "label=com.docker.compose.project.working_dir=$panel_home/.local/share/bifrost" \
      --filter health=healthy --format '{{.ID}}') || return 0
    [[ "$containers" =~ ^[a-f0-9]{12}$ ]] || return 0
    container=$containers
    running=$(timeout 15s "${panel[@]}" docker inspect --format '{{.Config.Image}} {{.State.Health.Status}}' "$container") || return 0
    read -r image health <<< "$running"
    [[ "$health" == healthy && "$image" == bifrost/"$service":* ]] || return 0
    target=${image#*:}
    [[ -z "$release" || "$target" == "$release" ]] || return 0
    release=$target
  done
  # Use the same release shape across components. A recovered panel cannot
  # drive an automatic downgrade of the Agent.
  python3 - "$previous" "$target" <<'AGENT_RELEASE_ORDER' || return 0
import re, sys

def version(value):
    match = re.fullmatch(r'v([0-9]{1,4})\.([0-9]{1,4})\.([0-9]{1,4})(?:-(alpha|installtest|beta)\.([0-9]{1,8})(?:\.([0-9]{1,8}))?)?', value)
    if not match:
        raise ValueError('Unsupported release')
    major, minor, patch, stage, prerelease, revision = match.groups()
    stage_order = {None: 2, 'beta': 1, 'alpha': 0, 'installtest': 0}
    return (int(major), int(minor), int(patch), stage_order[stage], int(prerelease or 0), int(revision or 0))

try:
    upgrade = version(sys.argv[2]) > version(sys.argv[1])
except ValueError:
    upgrade = False
raise SystemExit(0 if upgrade else 1)
AGENT_RELEASE_ORDER
  # Wait for the panel's checkpoint transaction to finish, including HTTPS.
  timeout 15s "${panel[@]}" python3 - "$panel_home/.local/share/bifrost/update-journal.json" "$target" <<'COMPLETED_PANEL' || return 0
import json, sys
try:
    with open(sys.argv[1], encoding='utf-8') as stream:
        state = json.loads(stream.read(65537))
    ready = state.get('phase') == 'complete' and state.get('candidate') == sys.argv[2]
except (OSError, ValueError, AttributeError):
    ready = False
raise SystemExit(0 if ready else 1)
COMPLETED_PANEL
  [[ -f /home/bifrost-games/.config/bifrost-host-agent/host-agent.json ]] || return 0
  # An interrupted upgrade must not be reported as completed.
  touch "$directory/retry"
  VERSION=$target BIFROST_PREJOIN_UPGRADE=1 BIFROST_PREJOIN_FOLLOW=1 prepare_automatic_instance_host
  local record
  record=$(mktemp "$directory/version.XXXXXX")
  printf '%s\n' "$target" > "$record"
  chmod 0644 "$record"
  mv -T -- "$record" "$directory/version"
  rm -f -- "$directory/retry"
}

automated_bootstrap() {
  local script
  script=$(readlink -f "${BASH_SOURCE[0]}")
  if [[ $(id -u) -ne 0 ]]; then
    printf '\nAdministrator authentication is needed once to prepare the VM and create bifrost.\n'
    if command -v sudo >/dev/null && sudo -v; then
      exec sudo -- env BIFROST_INSTALL_ADVANCED="${BIFROST_INSTALL_ADVANCED:-0}" BIFROST_RELEASE_DIRECTORY="${BIFROST_RELEASE_DIRECTORY:-}" BIFROST_REINSTALL="${BIFROST_REINSTALL:-0}" BIFROST_RESUME="${BIFROST_RESUME:-0}" BIFROST_INSTALL_ROLE="${BIFROST_INSTALL_ROLE:-controller}" bash "$script" --bootstrap
    elif command -v su >/dev/null; then
      local command_line
      printf -v command_line 'exec env BIFROST_INSTALL_ADVANCED=%q BIFROST_RELEASE_DIRECTORY=%q BIFROST_REINSTALL=%q BIFROST_RESUME=%q BIFROST_INSTALL_ROLE=%q bash %q --bootstrap' "${BIFROST_INSTALL_ADVANCED:-0}" "${BIFROST_RELEASE_DIRECTORY:-}" "${BIFROST_REINSTALL:-0}" "${BIFROST_RESUME:-0}" "${BIFROST_INSTALL_ROLE:-controller}" "$script"
      printf 'Enter the VM root password at the following prompt.\n'
      exec su -s /bin/bash -c "$command_line" root
    else
      fail 'This VM provides neither sudo nor su for administrator authentication.'
    fi
  fi
  [[ $(uname -s) == Linux && $(uname -m) == x86_64 ]] || fail 'Linux x86_64 is required.'
  [[ -r /etc/os-release ]] || fail 'Cannot identify the VM operating system.'
  export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
  cd / || fail 'Cannot select a safe VM preparation directory.'
  # os-release defines VERSION too. Read only ID in a subshell so the
  # subsequent local Host downloads retain this installer's matched release.
  local os_id
  os_id=$(. /etc/os-release; printf '%s' "${ID:-}")
  case "$os_id" in debian|ubuntu) ;; *) fail 'Automatic VM preparation currently supports Debian and Ubuntu.';; esac
  printf '\nPreparing VM prerequisites (the Bifrost application will run only as bifrost).\n'
  ui_banner
  ui_step 'VM PREPARATION' 'One-time administrator setup; the application runs as bifrost.'
  run_task 'Refresh Debian/Ubuntu package sources' apt-get -q update
  run_task 'Install VM prerequisites' env DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=600 -q install -y uidmap kmod dbus-user-session iptables python3 openssl ca-certificates curl tar
  modprobe nf_tables
  printf 'nf_tables\n' > /etc/modules-load.d/bifrost-rootless.conf
  prepare_account
  if [[ "${BIFROST_INSTALL_ROLE:-controller}" == instance && -e /home/bifrost-games/.config/bifrost-host-agent/host-agent.json ]]; then fail 'An automatic local Host already exists. Preserve its credentials and games; use the update/recovery path instead of wiping its panel.'; fi
  local uid account_home copied
  uid=$(id -u bifrost); account_home=$(getent passwd bifrost | cut -d: -f6)
  prepare_docker_packages "$account_home"
  if [[ -r /proc/sys/kernel/apparmor_restrict_unprivileged_userns && $(cat /proc/sys/kernel/apparmor_restrict_unprivileged_userns) == 1 ]]; then
    [[ "$account_home" == /home/bifrost ]] || fail 'The rootlesskit AppArmor profile requires the managed /home/bifrost account.'
    command -v apparmor_parser >/dev/null || run_task 'Install Ubuntu AppArmor profile tools' env DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=600 -q install -y apparmor
    local profile=/etc/apparmor.d/bifrost-rootlesskit next
    next=$(mktemp)
    cat > "$next" <<'BIFROST_ROOTLESSKIT_APPARMOR'
abi <abi/4.0>,
include <tunables/global>
"/home/bifrost/bin/rootlesskit" flags=(unconfined) {
  userns,
  include if exists <local/bifrost-rootlesskit>
}
BIFROST_ROOTLESSKIT_APPARMOR
    if [[ -e "$profile" ]]; then cmp -s "$next" "$profile" || { rm -f "$next"; fail 'Existing Bifrost rootlesskit AppArmor profile differs; preserve it for administrator review.'; }; fi
    install -o root -g root -m 0644 "$next" "$profile"; rm -f "$next"
    apparmor_parser -r "$profile" || fail 'Could not load the path-specific rootlesskit AppArmor profile.'
  fi
  # Start the user manager independently of an SSH login; no account password is required.
  systemctl start "user@$uid.service"
  [[ -S "/run/user/$uid/bus" ]] || fail 'The bifrost user session bus did not start.'
  install -d -m 0700 -o bifrost -g "$(id -gn bifrost)" "$account_home/.local" "$account_home/.local/share" "$account_home/.local/share/bifrost-bootstrap"
  copied="$account_home/.local/share/bifrost-bootstrap/install.sh"
  [[ "$script" == "$copied" ]] || install -m 0700 -o bifrost -g "$(id -gn bifrost)" "$script" "$copied"
  printf '\nVM preparation complete. Continuing installation as bifrost (UID %s).\n' "$uid"
  runuser -u bifrost -- env -i BIFROST_INSTALL_ADVANCED="${BIFROST_INSTALL_ADVANCED:-0}" BIFROST_RELEASE_DIRECTORY="${BIFROST_RELEASE_DIRECTORY:-}" HOME="$account_home" USER=bifrost LOGNAME=bifrost PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin XDG_RUNTIME_DIR="/run/user/$uid" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$uid/bus" TERM="${TERM:-xterm}" BIFROST_REINSTALL="${BIFROST_REINSTALL:-0}" BIFROST_RESUME="${BIFROST_RESUME:-0}" BIFROST_INSTALL_ROLE="${BIFROST_INSTALL_ROLE:-controller}" bash "$copied"
  if [[ "${BIFROST_INSTALL_ROLE:-controller}" == instance ]]; then
    prepare_automatic_instance_host
    enable_local_agent_updates
  fi
  ui_step "INSTALLATION READY FOR BROWSER SETUP" "All selected terminal preparation is complete. Open the panel URL above; create your administrator, save MFA recovery codes, review licensing and approve the prepared Host."
  exit 0
}

require_host_runtime() {
  # runuser preserves the caller's cwd; Podman must not inherit a private
  # administrator home that this game account cannot traverse.
  cd -- "$HOME" || fail 'Cannot enter the game account home directory.'
  command -v python3 >/dev/null || fail 'Python 3 is required to safely unpack the Host Agent package.'
  command -v sha256sum >/dev/null || fail 'sha256sum is required to verify the Host Agent package.'
  BIFROST_NODE_BIN="${BIFROST_NODE_BIN:-}"
  if [[ -z "$BIFROST_NODE_BIN" && -x /opt/bifrost-node-v24.22.3/bin/node ]]; then BIFROST_NODE_BIN=/opt/bifrost-node-v24.22.3/bin/node; fi
  if [[ -z "$BIFROST_NODE_BIN" ]]; then BIFROST_NODE_BIN="$(command -v node || true)"; fi
  export BIFROST_NODE_BIN
  [[ -x "$BIFROST_NODE_BIN" ]] && "$BIFROST_NODE_BIN" -e 'const [major,minor,patch]=process.versions.node.split(".").map(Number);process.exit(major===24 && (minor>22 || (minor===22 && patch>=3)) ? 0 : 1)' || fail 'Instance Host needs Node.js 24.22.3 or later in 24.x. Use the prepared runtime or update Node for this account, then rerun.'
  command -v podman >/dev/null || fail 'Instance Host needs rootless Podman available to this account.'
  [[ "$(podman info --format '{{.Host.Security.Rootless}}' 2>/dev/null || true)" == true ]] || fail 'Could not verify rootless Podman. Run podman info from this account home directory to inspect the error.'
  systemctl --user show-environment >/dev/null 2>&1 || fail 'A systemd user manager is unavailable. Sign in as the regular game-server operator account and retry.'
}

install_instance_host() {
  [[ $(id -u) -ne 0 ]] || fail 'Run Instance Host setup as the regular account that will own its game services; do not use sudo.'
  require_host_runtime
  local stage package checksum_file digest
  mkdir -p -m 0700 "$HOME/.local/share"
  stage=$(mktemp -d "$HOME/.local/share/bifrost-host-setup.XXXXXX")
  package="$stage/package"
  checksum_file="$stage/bifrost-linux-host-agent.zip.sha256"
  ui_banner
  ui_step 'INSTANCE HOST   Connect this game machine' 'This installs the outbound Host Agent under your current account.'
  fetch_release_asset "bifrost-linux-host-agent.zip" "$stage/bifrost-linux-host-agent.zip" || fail 'Could not download the Host Agent package for this release.'
  fetch_release_asset "bifrost-linux-host-agent.zip.sha256" "$checksum_file" || fail 'Could not download the Host Agent checksum.'
  verify_signed_release "$stage" bifrost-linux-host-agent.zip
  (cd "$stage" && sha256sum --check bifrost-linux-host-agent.zip.sha256) || fail 'Host Agent package checksum failed.'
  python3 - "$stage/bifrost-linux-host-agent.zip" "$package" <<'HOST_ZIP_PY'
import os,pathlib,stat,sys,zipfile,tempfile,hashlib
def stream_sha256(stream):
    digest=hashlib.sha256()
    for chunk in iter(lambda:stream.read(1024*1024),b''):digest.update(chunk)
    return digest.digest()
archive,destination=sys.argv[1:]
final=pathlib.Path(destination)
if final.parent.resolve()!=final.parent or final.is_symlink():raise SystemExit("Unsafe Host package destination.")
existing=final.exists()
root=final.resolve(strict=True) if existing else pathlib.Path(tempfile.mkdtemp(prefix=".bifrost-package-",dir=final.parent));seen=set();total=0
with zipfile.ZipFile(archive) as source:
    entries=source.infolist()
    if not entries or len(entries)>10000:raise SystemExit('Invalid Host Agent package entry count.')
    for entry in entries:
        name=entry.filename;path=pathlib.PurePosixPath(name);mode=entry.external_attr>>16;kind=stat.S_IFMT(mode)
        if not name or name.startswith('/') or '\\' in name or ':' in name or any(part in ('','.','..') for part in name.rstrip('/').split('/')):raise SystemExit('Unsafe Host Agent package path.')
        if name.casefold() in seen:raise SystemExit('Duplicate Host Agent package path.')
        seen.add(name.casefold())
        if kind not in (0,stat.S_IFREG,stat.S_IFDIR):raise SystemExit('Host Agent package contains a link or special file.')
        total+=entry.file_size
        if entry.file_size>512*1024*1024 or total>1024*1024*1024:raise SystemExit('Host Agent package exceeds its extraction limit.')
    for entry in entries:
        target=root.joinpath(*pathlib.PurePosixPath(entry.filename).parts)
        if os.path.commonpath((str(root),str(target.resolve(strict=False))))!=str(root):raise SystemExit('Host Agent package path escapes its staging directory.')
        if existing:
            if target.is_symlink() or target.resolve()!=target:raise SystemExit('Unsafe retained Host package file.')
            if entry.is_dir():
                if not target.is_dir():raise SystemExit('Incomplete retained Host package.')
                continue
            if not target.is_file() or target.stat().st_uid!=os.getuid() or target.stat().st_nlink!=1 or target.stat().st_size!=entry.file_size:raise SystemExit('Invalid retained Host package.')
            with target.open('rb') as current,source.open(entry) as expected:
                if stream_sha256(current)!=stream_sha256(expected):raise SystemExit('Retained Host package differs; it was preserved.')
            continue
        if entry.is_dir():target.mkdir(mode=0o700,parents=True,exist_ok=True);continue
        target.parent.mkdir(mode=0o700,parents=True,exist_ok=True)
        fd=os.open(target,os.O_WRONLY|os.O_CREAT|os.O_EXCL|getattr(os,'O_NOFOLLOW',0),0o600)
        with os.fdopen(fd,'wb') as out,source.open(entry) as inp:
            while True:
                chunk=inp.read(1024*1024)
                if not chunk:break
                out.write(chunk)
            out.flush();os.fsync(out.fileno())
if not existing:os.rename(root,final)
HOST_ZIP_PY
  [[ -f "$package/install-agent.sh" && -f "$package/dist/enroll.js" ]] || fail 'The downloaded Host Agent package is incomplete.'
  digest=$(sha256sum "$stage/bifrost-linux-host-agent.zip" | awk '{print $1}')
  printf '%s\n' "$digest" > "$package/.bifrost-package-sha256"
  chmod 0600 "$package/.bifrost-package-sha256"
  if [[ "${HOST_FLAGS[*]}" == *--join-instance* ]]; then
    printf '\nUse the private join ticket from this Instance setup, plus a fresh Host code generated on its chosen parent Controller. The Agent will ask for this Instance panel URL first.\n'
  else
    printf '\nCreate a fresh one-use code in the Controller under Hosts â†’ Add host. The Host Agent will ask for the Controller panel HTTPS URL and that code.\n'
  fi
  bash "$package/install-agent.sh" "$package" "${HOST_FLAGS[@]}"
  rm -rf -- "$stage"
  ui_ok 'Instance Host enrolled and its user service is enabled.'
  printf '  Enrollment connects this machine to the fleet; install a reviewed game Blueprint separately.\n'
}

if [[ "${BIFROST_REINSTALL:-0}" == 1 || "${1:-}" == --reinstall ]]; then fail "Legacy --reinstall is disabled. Data preserved; use the separately reviewed full Instance reset command."; fi
if [[ "${1:-}" == --verify-release ]]; then
  shift; verify_local_release "$@"; exit $?
fi
if [[ "${1:-}" == --recover-panel ]]; then
  [[ $# -eq 1 ]] || fail 'Unexpected recovery arguments.'
  [[ $(id -un) == bifrost && $(id -u) != 0 ]] || fail 'Use the existing non-root bifrost service account for recovery.'
  [[ -r /dev/tty ]] || fail 'Run panel recovery in an interactive terminal.'
  recovery_stage=$(mktemp -d)
  trap 'rm -f -- "$recovery_stage"/{update-recovery.py,release-signing-public.pem,release-manifest.json,release-manifest.sig,release-manifest.py}; rmdir -- "$recovery_stage"' EXIT
  fetch_release_asset update-recovery.py "$recovery_stage/update-recovery.py"
  verify_signed_release "$recovery_stage" update-recovery.py
  export DOCKER_HOST="unix:///run/user/$(id -u)/docker.sock"
  recovery_root="$HOME/.local/share/bifrost"
  python3 -B "$recovery_stage/update-recovery.py" review --root "$recovery_root"
  read -r -p 'Type RECOVER followed by the exact checkpoint ID: ' confirmation </dev/tty || fail 'Recovery confirmation was not received.'
  python3 -B "$recovery_stage/update-recovery.py" recover --root "$recovery_root" --confirmation "$confirmation"
  exit 0
fi
if [[ "${1:-}" == --update ]]; then
  [[ $# -eq 1 ]] || fail 'Unexpected arguments.'
  update_stage=$(mktemp -d)
  fetch_release_asset "update.sh" "$update_stage/update.sh"
  verify_signed_release "$update_stage" update.sh
  grep -qx "VERSION=$VERSION" "$update_stage/update.sh" || fail 'Pinned updater version differs from the requested release.'
  bash "$update_stage/update.sh"
  rm -f "$update_stage/update.sh" "$update_stage/release-signing-public.pem" "$update_stage/release-manifest.json" "$update_stage/release-manifest.sig" "$update_stage/release-manifest.py"; rmdir "$update_stage"
  exit 0
fi
[[ "${1:-}" != --help ]] || { echo 'Use --recover-panel as the existing bifrost account to recover a retained checkpoint. Use --verify-release /absolute/directory to verify every signed local artifact without installing. Set BIFROST_RELEASE_DIRECTORY to that physical local directory for unpublished testing; missing assets fail without network fallback. Docker/vendor prerequisites still need their normal sources. Run bash install.sh to choose Controller, standalone Instance node, or Hybrid. Pass --controller, --instance, or --hybrid; --host installs only an Agent for an existing Controller. Fresh amd64 Instances prepare an isolated Host. After licensing, independent setup authorizes it locally; a Controller join requires that Controller approval. Earlier/manual Installs can use --host --join-instance. --resume-local-host resumes interrupted fresh preparation as root, and --resume-local-host --upgrade updates that Instance VM’s local Agent. Existing independently installed Hosts can use --host --upgrade; revoked Hosts can use --host --upgrade --re-enroll.'; exit 0; }
if [[ "${1:-}" == --follow-local-panel ]]; then
  [[ $# -eq 1 ]] || fail 'The local Agent watcher accepts no arguments.'
  follow_local_panel
  exit 0
fi
if [[ "${1:-}" == --resume-local-host ]]; then
  [[ $(id -u) -eq 0 && ( $# -eq 1 || ( $# -eq 2 && "$2" == --upgrade ) ) ]] || fail 'Resume local Host preparation as the VM administrator. Use --upgrade to update the prepared local Agent while preserving its enrollment and games.'
  BIFROST_PREJOIN_UPGRADE=0; [[ ${2:-} != --upgrade ]] || BIFROST_PREJOIN_UPGRADE=1
  [[ $(uname -s) == Linux && $(uname -m) == x86_64 ]] || fail 'Linux x86_64 is required.'
  prepare_automatic_instance_host
  enable_local_agent_updates
  exit 0
fi
HOST_FLAGS=()
if [[ "${1:-}" == --host ]]; then
  BIFROST_INSTALL_ROLE=host
  shift
  while [[ $# -gt 0 ]]; do
    case "$1" in --upgrade|--re-enroll|--join-instance) HOST_FLAGS+=("$1"); shift;; *) fail 'Host accepts only --upgrade, --re-enroll and --join-instance.';; esac
  done
  [[ ${#HOST_FLAGS[@]} -le 1 || "${HOST_FLAGS[*]}" != *--join-instance* ]] || fail 'Fresh joining cannot be combined with upgrade or re-enrollment.'
elif [[ "${1:-}" == --controller || "${1:-}" == --instance || "${1:-}" == --hybrid ]]; then
  BIFROST_INSTALL_ROLE="${1#--}"
  shift
  case "${1:-}" in --reinstall) fail "Legacy --reinstall is disabled. Data preserved; use the separately reviewed full Instance reset command.";; --resume) export BIFROST_RESUME=1; shift;; esac
  [[ $# -eq 0 ]] || fail 'A node role accepts only an optional --resume.'
elif [[ "${1:-}" == --reinstall || "${1:-}" == --resume || "${1:-}" == --prepare-account || "${1:-}" == --bootstrap ]]; then
  BIFROST_INSTALL_ROLE="${BIFROST_INSTALL_ROLE:-controller}"
elif [[ -z "${BIFROST_INSTALL_ROLE:-}" ]]; then
  [[ -r /dev/tty ]] || fail 'Choose --controller, --instance, --hybrid or --host when running without a terminal.'
  ui_banner
  ui_step '01 / 06   Choose this machineâ€™s role' 'Controller manages a fleet. Instance manages this machine. Hybrid does both.'
  printf "\n  1) Controller â€” central fleet panel; separate game Hosts\n  2) Standalone Instance node â€” local panel and local game Host; can pair later\n  3) Hybrid â€” fleet Controller plus a local game Host\n  4) Host Agent only â€” join an existing Controller; no new panel\n\n"
  printf '  A game instance is one server created later in the Controller panel.\n'
  printf '  For one game server, you still need a Controller and an enrolled Host.\n'
  printf '  The Instance bootstrap prepares an isolated local Host for independent management or an explicitly chosen parent. Hybrid local Hosts still use separate account preparation.\n  Complete panel setup and licensing, then enroll its local Agent or choose a verified parent Controller.\n\n'
  read -r -p 'Select 1, 2, 3 or 4: ' install_choice </dev/tty
  case "$install_choice" in 1) BIFROST_INSTALL_ROLE=controller;; 2) BIFROST_INSTALL_ROLE=instance;; 3) BIFROST_INSTALL_ROLE=hybrid;; 4) BIFROST_INSTALL_ROLE=host;; *) fail 'Choose a displayed node role or Host Agent only.';; esac
fi
case "$BIFROST_INSTALL_ROLE" in host) install_instance_host; exit 0;; controller|instance|hybrid) ;; *) fail 'Installation role is missing; choose Controller, Instance, Hybrid or Host Agent.';; esac
if [[ "${1:-}" == --reinstall || "${BIFROST_REINSTALL:-0}" == 1 ]]; then fail "Legacy --reinstall is disabled. Data preserved; use the separately reviewed full Instance reset command."; fi
if [[ "${1:-}" == --resume ]]; then export BIFROST_RESUME=1; shift; fi
case "${1:-}" in
  --prepare-account|--bootstrap) [[ $# -eq 1 ]] || fail 'Unexpected arguments.'; automated_bootstrap;;
  '') [[ $# -eq 0 ]] || fail 'Unexpected arguments.'; [[ $(id -un) == bifrost && $(id -u) -ne 0 ]] || automated_bootstrap;;
  *) fail 'Unknown argument.';;
esac
assert_service_account
[[ $(uname -s) == Linux && $(uname -m) == x86_64 ]] || fail 'Linux x86_64 is required.'
[[ "$INSTALL_DIR" == /* && "$INSTALL_DIR" != / && "$INSTALL_DIR" != "$HOME" ]] || fail 'Invalid installation directory.'
if [[ -e "$INSTALL_DIR" ]]; then
  [[ "${BIFROST_RESUME:-0}" == 1 && -d "$INSTALL_DIR" && ! -L "$INSTALL_DIR" && ! -e "$INSTALL_DIR/.env" && -f "$INSTALL_DIR/customer-images.tar" && -f "$INSTALL_DIR/IMAGE-LOCK.json" && -f "$INSTALL_DIR/.env.example" && -d "$INSTALL_DIR/secrets" ]] || fail "Existing installation preserved: $INSTALL_DIR. For an interrupted pre-configuration install only, use bash install.sh --resume."
  [[ $(stat -c %u "$INSTALL_DIR") -eq $(id -u) ]] || fail 'Installation is owned by another account.'
  for name in postgres_owner_password.txt bifrost_app_password.txt rate_limit_pepper.txt mfa_encryption_key.txt agent-job-signing-private.pem agent-job-signing-public.pem panel-key.pem panel-cert.pem; do
    [[ -s "$INSTALL_DIR/secrets/$name" && ! -L "$INSTALL_DIR/secrets/$name" ]] || fail "Cannot resume: missing or unsafe credential $name."
  done
else
  [[ "${BIFROST_RESUME:-0}" != 1 ]] || fail 'No interrupted installation exists to resume.'
fi
[[ -r /dev/tty ]] || fail 'Run from an interactive terminal.'
ui_banner
printf '\nThank you for downloading the TROA Bifrost Server Manager\n\nWe hope you enjoy! Please report any issues in our support Discord:\n  discord.gg/troainc\nLearn more about our projects:\n  therealmsofasgard.com\n'
ui_step '02 / 06   Prepare your account' 'Checking your tools and rootless Docker.'
for tool in sha256sum tar awk sed sort; do command -v "$tool" >/dev/null || fail "Missing base OS tool: $tool"; done
bootstrap_prerequisites
ui_step '03 / 06   Make it yours' 'Choose the address and port for your new panel.'
default_address=$(hostname -I 2>/dev/null | awk '{print $1}')
address_prompt="VM IP or hostname${default_address:+ [$default_address]}: "
while true; do
  read -r -p "$address_prompt" address </dev/tty || fail 'No panel address was received.'
  address=${address:-$default_address}
  if [[ "$address" =~ ^[A-Za-z0-9][A-Za-z0-9.-]*$ && "${address,,}" != localhost ]]; then break; fi
  printf 'Enter a VM hostname or IPv4 address reachable from your browser, without a URL or port.\n' >&2
done
port=8443
if [[ ${BIFROST_INSTALL_ADVANCED:-0} == 1 ]]; then read -r -p 'HTTPS port [8443]: ' port </dev/tty; port=${port:-8443}; fi
printf 'Using HTTPS port %s. Advanced settings: BIFROST_INSTALL_ADVANCED=1.\n' "$port"
[[ "$port" =~ ^[0-9]{4,5}$ && "$port" -ge 1024 && "$port" -le 65535 ]] || fail 'Choose a port from 1024 to 65535.'
printf "Installing in the dedicated service directory: %s\n" "$INSTALL_DIR"
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
if [[ "${BIFROST_RESUME:-0}" != 1 ]]; then
ui_step '04 / 06   Download your command center' 'Downloading the release, then verifying its checksum.'
bundle="bifrost-linux-amd64-$VERSION.tar.gz"
base="https://github.com/troainc/Bifrost-Server-Manager-Public/releases/download/$VERSION"
fetch_release_asset "$bundle" "$scratch/$bundle" || fail 'Application download failed.'
fetch_release_asset SHA256SUMS "$scratch/SHA256SUMS" || fail 'Checksum download failed.'
verify_signed_release "$scratch" "$bundle"
(cd "$scratch" && grep -F "  $bundle" SHA256SUMS | sha256sum --check --status) || fail 'Checksum verification failed.'
python3 - "$scratch/$bundle" "$scratch/package" <<'PY'
import pathlib,sys,tarfile,shutil
root=pathlib.Path(sys.argv[2]);root.mkdir(mode=0o700)
with tarfile.open(sys.argv[1],'r:gz') as archive:
    entries=archive.getmembers();seen=set();total=0
    if not entries or len(entries)>1000:raise SystemExit('Invalid package.')
    for entry in entries:
        path=pathlib.PurePosixPath(entry.name);key=str(path).casefold();total+=entry.size
        if path.is_absolute() or '..' in path.parts or key in seen or not(entry.isfile() or entry.isdir()) or total>4*1024**3:raise SystemExit('Unsafe package.')
        seen.add(key)
    # Debian 12's Python may lack tarfile's filter argument. All entries were
    # validated above; copy regular contents only into this new private tree,
    # never materialize links, ownership, set-id bits or archive permissions.
    for entry in entries:
        target=root/pathlib.PurePosixPath(entry.name)
        if entry.isdir():target.mkdir(mode=0o700,parents=True,exist_ok=True)
        else:
            target.parent.mkdir(mode=0o700,parents=True,exist_ok=True)
            with archive.extractfile(entry) as source,target.open('xb') as output:shutil.copyfileobj(source,output,1024*1024)
            target.chmod(0o600)
PY
ui_step '05 / 06   Secure your installation' 'Creating private credentials and HTTPS configuration.'
mkdir -p "$(dirname "$INSTALL_DIR")"
mkdir -m 0700 "$INSTALL_DIR"
cp -a "$scratch/package/." "$INSTALL_DIR/"
# Public config is read by non-root processes inside the rootless containers.
# Keep the installer's restrictive umask for credentials, then explicitly open
# only the shipped public config directory and regular config files.
[[ -d "$INSTALL_DIR/config" && ! -L "$INSTALL_DIR/config" ]] || fail 'Installed public config directory is missing or unsafe.'
chmod 0755 "$INSTALL_DIR/config"
for public_config in "$INSTALL_DIR/config/"*; do
  [[ -f "$public_config" && ! -L "$public_config" ]] || fail 'Installed public config contains an unexpected entry.'
  chmod 0644 "$public_config"
done
mkdir -m 0700 "$INSTALL_DIR/secrets"
mkdir -m 0755 "$INSTALL_DIR/panel-updater"
for name in postgres_owner_password bifrost_app_password rate_limit_pepper; do openssl rand -base64 48 | tr -d '\n' > "$INSTALL_DIR/secrets/$name.txt"; done
openssl rand -base64 32 | tr -d '\n' > "$INSTALL_DIR/secrets/mfa_encryption_key.txt"
openssl genpkey -algorithm ED25519 -out "$INSTALL_DIR/secrets/agent-job-signing-private.pem" 2>/dev/null
openssl pkey -in "$INSTALL_DIR/secrets/agent-job-signing-private.pem" -pubout -out "$INSTALL_DIR/secrets/agent-job-signing-public.pem" 2>/dev/null
san="DNS:$address"
[[ "$address" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] && san="IP:$address"
openssl req -x509 -newkey rsa:3072 -nodes -days 365 -subj "/CN=$address" -addext "subjectAltName=$san" -keyout "$INSTALL_DIR/secrets/panel-key.pem" -out "$INSTALL_DIR/secrets/panel-cert.pem" >/dev/null 2>&1
# The 0700 parent protects these files on the host; service-specific read-only mounts allow non-root container identities to read them.
printf '{"enabled":false}\n' > "$INSTALL_DIR/secrets/local-host-bootstrap.json"
chmod 0644 "$INSTALL_DIR"/secrets/*
else
  printf '\nResuming configuration with existing package and credentials.\n'
fi
network_ids=$(docker network ls -q)
if [[ -n "$network_ids" ]]; then docker network inspect $network_ids > "$scratch/networks.json"; else echo '[]' > "$scratch/networks.json"; fi
python3 - "$INSTALL_DIR" "$address" "$port" "$scratch/networks.json" "$BIFROST_INSTALL_ROLE" <<'PY'
import ipaddress,json,pathlib,sys,socket
root=pathlib.Path(sys.argv[1]);used=[]
for network in json.loads(pathlib.Path(sys.argv[4]).read_text()):
    for item in (network.get('IPAM') or {}).get('Config') or []:
        if item.get('Subnet'):used.append(ipaddress.ip_network(item['Subnet'],strict=False))
for index in range(256):
    subnet=ipaddress.ip_network(f'10.240.{index}.0/24')
    if not any(subnet.overlaps(existing) for existing in used):break
else:raise SystemExit('No available Docker subnet.')
values={'BIFROST_NODE_ROLE':sys.argv[5],'BIFROST_NODE_HOSTNAME':socket.gethostname(),'BIFROST_PUBLIC_URL':f'https://{sys.argv[2]}:{sys.argv[3]}','BIFROST_HTTPS_PORT':sys.argv[3],'BIFROST_PRIVATE_SUBNET':str(subnet),'BIFROST_WEB_NETWORK_IP':str(subnet.network_address+10),'BIFROST_TRUSTED_PROXIES':f'127.0.0.1,::1,{subnet.network_address+10}'}
env=root/'.env';env.write_text((root/'.env.example').read_text()+'\n'+'\n'.join(f'{k}={v}' for k,v in values.items())+'\n');env.chmod(0o600)
PY
printf '\nLicensing uses your installation identifier and check-ins; optional analytics stays off.\n'
configure_license=y
if [[ ${BIFROST_INSTALL_ADVANCED:-0} == 1 ]]; then read -r -p 'Configure the TROA license service now? [Y/n]: ' configure_license </dev/tty; fi
if [[ "$configure_license" != [Nn] ]]; then
  license_url=https://bifrost.therealmsofasgard.com/api
  if [[ ${BIFROST_INSTALL_ADVANCED:-0} == 1 ]]; then read -r -p 'Master license HTTPS URL [https://bifrost.therealmsofasgard.com/api]: ' license_url </dev/tty; fi
  license_url=${license_url:-https://bifrost.therealmsofasgard.com/api}
  key_file=$INSTALL_DIR/config/license-signing-public.pem
  if [[ ${BIFROST_INSTALL_ADVANCED:-0} == 1 ]]; then read -r -p 'Matching public verification PEM path (Enter uses bundled TROA key): ' key_file </dev/tty; fi
  key_file=${key_file:-$INSTALL_DIR/config/license-signing-public.pem}
  python3 - "$INSTALL_DIR" "$license_url" "$key_file" <<'LICENSE_SETUP_PY'
import pathlib,re,subprocess,sys,urllib.parse
root=pathlib.Path(sys.argv[1]); raw=sys.argv[2]; key=pathlib.Path(sys.argv[3])
url=urllib.parse.urlsplit(raw)
try: port=url.port
except ValueError: raise SystemExit('Invalid license service port.')
if (url.scheme!='https' or not url.hostname or url.username is not None or url.password is not None
    or url.query or url.fragment or url.path.rstrip('/') not in ('','/api')
    or any(c.isspace() or ord(c)<32 or c in "'\"\\$`#" for c in raw)
    or not re.fullmatch(r'[A-Za-z0-9.:-]+',url.hostname)
    or port is not None and not 1<=port<=65535):
    raise SystemExit('Use an HTTPS license service root or /api URL without credentials or extra parameters.')
if not key.is_file() or key.is_symlink() or not 0<key.stat().st_size<=4096:
    raise SystemExit('Use a regular matching public verification PEM file (maximum 4096 bytes).')
data=key.read_bytes()
if not re.fullmatch(rb'\s*-----BEGIN PUBLIC KEY-----\s+[A-Za-z0-9+/=\r\n]+-----END PUBLIC KEY-----\s*',data):
    raise SystemExit('Only a public key is accepted; never supply an issuer private key.')
check=subprocess.run(['openssl','pkey','-pubin','-outform','DER'],input=data,capture_output=True)
prefix=bytes.fromhex('3059301306072a8648ce3d020106082a8648ce3d03010703420004')
if check.returncode or len(check.stdout)!=91 or not check.stdout.startswith(prefix):
    raise SystemExit('The Bifrost license issuer requires its matching P-256 public key.')
env=root/'.env'; config=root/'config'; destination=config/'license-signing-public.pem'
if env.is_symlink() or config.is_symlink() or destination.is_symlink() or not env.is_file() or not config.is_dir():
    raise SystemExit('Unsafe or missing installation configuration.')
lines=[line for line in env.read_text().splitlines() if line.partition('=')[0]!='BIFROST_LICENSE_URL']
destination.write_bytes(data);destination.chmod(0o644)
env.write_text('\n'.join(lines+[f'BIFROST_LICENSE_URL={raw.rstrip("/")}'])+'\n');env.chmod(0o600)
print('License connection configured. Activation still requires the privacy readiness gate and in-panel disclosure acceptance.')
LICENSE_SETUP_PY
else
  printf 'License configuration skipped. You can configure it later with the updater; game management remains gated.\n'
fi

if [[ "${BIFROST_INSTALL_ADVANCED:-0}" == 1 ]]; then
printf '\nThis is a testing release. Deployment review remains pending. You can authorize license testing here or later in the browser License & privacy page.\n'
read -r -p 'Enable license testing before completing your local review? [y/N, Enter keeps setting]: ' test_intake </dev/tty
case "$test_intake" in
  [Yy]|[Nn])
    test_value=false; [[ "$test_intake" != [Yy] ]] || test_value=true
    python3 - "$INSTALL_DIR/.env" "$test_value" <<'TEST_INTAKE_PY'
import pathlib,sys
p=pathlib.Path(sys.argv[1]);lines=[line for line in p.read_text().splitlines() if line.partition('=')[0]!='BIFROST_LICENSE_TEST_INTAKE']
p.write_text('\n'.join(lines+[f'BIFROST_LICENSE_TEST_INTAKE={sys.argv[2]}'])+'\n');p.chmod(0o600)
TEST_INTAKE_PY
    ;;
  '') ;;
  *) fail 'Answer y or n for testing intake.';;
esac
else
  printf 'Review licensing and any testing check-ins in the browser during activation.\n'
fi
run_task 'Load verified application images' docker load --input "$INSTALL_DIR/customer-images.tar"
python3 - "$INSTALL_DIR/customer-images.tar" "$INSTALL_DIR/IMAGE-LOCK.json" <<'IMAGE_IDENTITY_PY'
"""Verify Docker image identity against the checksummed release archive.

Classic Docker reports the config digest as Id; containerd reports the manifest
digest. Accept either only when archive metadata binds it to the locked config.
This file is embedded verbatim in both standalone installer scripts.
"""
import hashlib
import json
import pathlib
import re
import subprocess
import sys
import tarfile


def archive_identities(path):
    with tarfile.open(path, "r:") as archive:
        members = archive.getmembers()
        if len(members) > 10000:
            raise ValueError("Too many image archive entries")
        files = {}
        for member in members:
            name = str(pathlib.PurePosixPath(member.name))
            if name in files or name.startswith("/") or ".." in pathlib.PurePosixPath(name).parts:
                raise ValueError("Unsafe or duplicate image archive entry")
            files[name] = member

        def read_json(name, digest=None):
            member = files.get(name)
            if not member or not member.isfile() or not 0 < member.size <= 1024 * 1024:
                raise ValueError("Missing or unsafe image metadata: " + name)
            data = archive.extractfile(member).read()
            actual = "sha256:" + hashlib.sha256(data).hexdigest()
            if digest is not None and actual != digest:
                raise ValueError("Image metadata digest mismatch: " + name)
            return json.loads(data), actual

        saved, _ = read_json("manifest.json")
        identities = {}
        for image in saved:
            config, digest = read_json(image["Config"])
            if config.get("os") != "linux" or config.get("architecture") != "amd64":
                raise ValueError("Only Linux amd64 release images are supported")
            for tag in image.get("RepoTags") or []:
                if tag in identities:
                    raise ValueError("Ambiguous image tag: " + tag)
                identities[tag] = {"config": digest, "ids": {digest}}

        if "index.json" in files:
            index, _ = read_json("index.json")
            for descriptor in index["manifests"]:
                tag = descriptor.get("annotations", {}).get("io.containerd.image.name", "")
                if tag.startswith("docker.io/"):
                    tag = tag[len("docker.io/"):]
                if tag not in identities:
                    continue
                def manifest_data(item):
                    digest = item["digest"]
                    if not re.fullmatch(r"sha256:[a-f0-9]{64}", digest):
                        raise ValueError("Invalid OCI manifest digest")
                    data, _ = read_json("blobs/sha256/" + digest[7:], digest)
                    return data, digest

                manifest, digest = manifest_data(descriptor)
                if "manifests" in manifest:
                    # BuildKit's containerd store may tag an OCI index containing
                    # one runnable image and its non-runnable provenance record.
                    children = manifest["manifests"]
                    if manifest.get("schemaVersion") != 2 or not isinstance(children, list) or not 1 <= len(children) <= 8:
                        raise ValueError("Invalid or excessive OCI index")
                    runnable, attestations = [], []
                    for child in children:
                        body, child_digest = manifest_data(child)
                        if "manifests" in body:
                            raise ValueError("Nested OCI indexes are unsupported")
                        platform = child.get("platform", {})
                        annotations = child.get("annotations", {})
                        if platform.get("os") == "linux" and platform.get("architecture") == "amd64":
                            if body.get("config", {}).get("digest") != identities[tag]["config"]:
                                raise ValueError("OCI manifest/config identity mismatch: " + tag)
                            runnable.append(child_digest)
                        elif platform == {"architecture": "unknown", "os": "unknown"} and annotations.get("vnd.docker.reference.type") == "attestation-manifest":
                            attestations.append(annotations.get("vnd.docker.reference.digest"))
                        else:
                            raise ValueError("Unsupported OCI index platform")
                    if len(runnable) != 1 or any(reference != runnable[0] for reference in attestations):
                        raise ValueError("Ambiguous or unbound OCI index")
                    identities[tag]["ids"].update([digest, runnable[0]])
                    continue
                if manifest.get("config", {}).get("digest") != identities[tag]["config"]:
                    raise ValueError("OCI manifest/config identity mismatch: " + tag)
                identities[tag]["ids"].add(digest)
        return identities


def main(args):
    archive_path, lock_path = args[:2]
    identities = archive_identities(archive_path)
    if len(args) > 2 and args[2] == "--write-lock":
        tags = args[3:]
        if len(tags) != 3 or len(set(tags)) != 3:
            raise ValueError("Exactly three release image tags are required")
        lock = {tag: identities[tag]["config"] for tag in tags}
        pathlib.Path(lock_path).write_text(json.dumps(lock, indent=2) + "\n")
        return
    lock = json.loads(pathlib.Path(lock_path).read_text())
    if not isinstance(lock, dict) or len(lock) != 3:
        raise ValueError("Exactly three locked release images are required")
    for tag, expected in lock.items():
        if not re.fullmatch(r"bifrost/(control-plane|web|postgres):v[0-9]+\.[0-9]+\.[0-9]+-(?:installtest|alpha|beta)\.[0-9]+(?:\.[0-9]+)?", tag):
            raise ValueError("Unexpected release image tag: " + tag)
        if not isinstance(expected, str) or not re.fullmatch(r"sha256:[a-f0-9]{64}", expected):
            raise ValueError("Invalid locked configuration digest: " + tag)
        identity = identities.get(tag)
        if not identity or identity["config"] != expected:
            raise ValueError("Archive/lock configuration mismatch: " + tag)
        image = json.loads(subprocess.check_output(["docker", "image", "inspect", tag], text=True))[0]
        actual = image["Id"]
        if actual not in identity["ids"] or image.get("Os") != "linux" or image.get("Architecture") != "amd64":
            raise ValueError(f"Image identity mismatch: {tag}; loaded={actual}; allowed={','.join(sorted(identity['ids']))}")
        print(f"Verified {tag}: {actual} (locked config {expected})")


if __name__ == "__main__":
    try:
        main(sys.argv[1:])
    except (ValueError, KeyError, IndexError, OSError, tarfile.TarError, subprocess.CalledProcessError) as error:
        raise SystemExit(str(error))
IMAGE_IDENTITY_PY
rm -f "$INSTALL_DIR/customer-images.tar"
ui_step '06 / 06   Bring your panel online' 'Waiting for the database, API and web services to be healthy.'
cd "$INSTALL_DIR"
docker compose config --quiet
run_task 'Start and check all panel services' docker compose up -d --wait --wait-timeout 360
if [[ "$BIFROST_INSTALL_ROLE" == instance ]]; then
  python3 -B scripts/local-panel-updates.py configure || printf 'Panel update service unavailable. Use the manual update command until it is configured.\n' >&2
fi
ui_step 'PANEL SERVICES HEALTHY' 'The management services are healthy. If automatic local Host preparation was selected, wait for it to finish before browser setup.'
printf '\n  Node role: %s\n' "$BIFROST_INSTALL_ROLE"
if [[ "$BIFROST_INSTALL_ROLE" == instance || "$BIFROST_INSTALL_ROLE" == hybrid ]]; then
  if [[ "$BIFROST_INSTALL_ROLE" == instance ]]; then printf '  Automatic VM setup prepares your separate local Host. Do not run a second manual Host command.\n  In the browser, choose independent management or explicitly verify a parent Controller.\n'; else printf '  Hybrid local Hosts need a separately prepared game-service account and explicit Host enrollment.\n'; fi
fi
printf '\n  Panel     https://%s:%s/install\n  Account   bifrost (non-root)\n  Files     %s\n\n  Your test HTTPS certificate is self-signed.\n  Your browser will ask you to confirm it.\n\n  Support   discord.gg/troainc\n\n' "$address" "$port" "$INSTALL_DIR"
ui_rule
