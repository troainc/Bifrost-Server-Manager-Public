#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
VERSION=v0.1.0-alpha.56.41
# BIFROST_UNATTENDED_UPDATE=1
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

fail(){ printf '\nBifrost update: %s\n' "$*" >&2; exit 1; }
if [[ "${1:-}" == --verify-release ]];then shift;verify_local_release "$@";exit $?;fi
unattended=false
previous_version=''
if [[ "${1:-}" == --unattended ]]; then
  [[ $# -eq 2 && "$2" =~ ^v[0-9]+\.[0-9]+\.[0-9]+(-(installtest|alpha|beta)\.[0-9]+(\.[0-9]+)?)?$ ]] || fail 'Pass the exact installed version for an unattended update.'
  [[ $(id -un) == bifrost && $(id -u) != 0 ]] || fail 'Unattended updates require the existing bifrost service account.'
  unattended=true; previous_version="$2"
elif [[ $# -ne 0 ]]; then fail 'Unexpected update arguments.'; fi
script=$(readlink -f "${BASH_SOURCE[0]}")
if [[ $(id -un) != bifrost ]]; then
  if [[ $(id -u) != 0 ]]; then
    printf 'Administrator authentication is needed to switch to bifrost.\n'
    if command -v sudo >/dev/null && sudo -v; then exec sudo -- env BIFROST_RELEASE_DIRECTORY="${BIFROST_RELEASE_DIRECTORY:-}" bash "$script"; fi
    printf -v line 'exec env BIFROST_RELEASE_DIRECTORY=%q bash %q' "${BIFROST_RELEASE_DIRECTORY:-}" "$script"; exec su -s /bin/bash -c "$line" root
  fi
  export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
  cd / || fail 'Cannot select a safe update working directory.'
  command -v runuser >/dev/null || fail 'The VM is missing runuser (util-linux package).'
  uid=$(id -u bifrost); home=$(getent passwd bifrost | cut -d: -f6)
  [[ "$uid" != 0 ]] || fail 'bifrost must be non-root.'
  install -d -m 0700 -o bifrost -g "$(id -gn bifrost)" "$home/.local/share/bifrost-bootstrap"
  copied="$home/.local/share/bifrost-bootstrap/update.sh"
  [[ "$script" == "$copied" ]] || install -m 0700 -o bifrost -g "$(id -gn bifrost)" "$script" "$copied"
  exec runuser -u bifrost -- env -i BIFROST_RELEASE_DIRECTORY="${BIFROST_RELEASE_DIRECTORY:-}" HOME="$home" USER=bifrost LOGNAME=bifrost PATH="$home/.local/bin:$home/bin:/usr/bin:/bin:/usr/sbin:/sbin" XDG_RUNTIME_DIR="/run/user/$uid" DOCKER_HOST="unix:///run/user/$uid/docker.sock" bash "$copied"
fi
[[ $(id -u) != 0 ]] || fail 'Root runtime prohibited.'
export PATH="$HOME/.local/bin:$HOME/bin:$PATH:/usr/sbin:/sbin"
export DOCKER_HOST="unix:///run/user/$(id -u)/docker.sock"
ui_banner
ui_step 'UPDATE YOUR COMMAND CENTER' 'Your database, administrator and credentials will be preserved.'
root="$HOME/.local/share/bifrost"
[[ -f "$root/.env" && -d "$root/secrets" ]] || fail 'No configured installation exists.'
# Changing libc/locale implementations is not a safe in-place database update.
# Refuse older Debian bundles before downloading or modifying any installation data.
python3 - "$root/.env" <<'DATABASE_RUNTIME_PY'
import pathlib,sys
values=dict(line.split('=',1) for line in pathlib.Path(sys.argv[1]).read_text().splitlines() if '=' in line and not line.startswith('#'))
if values.get('BIFROST_POSTGRES_RUNTIME')!='alpine17-v1':
    raise SystemExit('This testing release requires a fresh installation or a separately verified database backup/restore migration. Existing Debian PostgreSQL data is unchanged; automatic cross-runtime update is refused.')
DATABASE_RUNTIME_PY
docker info --format '{{json .SecurityOptions}}' | grep -qi rootless || fail 'Rootless Docker is required.'
if [[ -z "${BIFROST_UPDATE_LOCK_FD:-}" ]]; then
  exec python3 - "$root" "$0" "$@" <<'LOCK_PY'
import fcntl,os,pathlib,stat,sys
root=pathlib.Path(sys.argv[1]);path=root/'update.lock'
if root.resolve()!=root.absolute() or root.stat().st_uid!=os.getuid() or root.stat().st_mode&0o077:raise SystemExit('Unsafe installation directory.')
fd=os.open(path,os.O_RDWR|os.O_CREAT|os.O_NOFOLLOW,0o600);info=os.fstat(fd)
if not stat.S_ISREG(info.st_mode) or info.st_nlink!=1 or info.st_uid!=os.getuid() or info.st_mode&0o077:raise SystemExit('Unsafe update lock.')
try:fcntl.flock(fd,fcntl.LOCK_EX|fcntl.LOCK_NB)
except BlockingIOError:raise SystemExit('Another updater or recovery operation holds the installation lock.')
os.set_inheritable(fd,True);os.environ['BIFROST_UPDATE_LOCK_FD']=str(fd)
os.execv('/bin/bash',['bash',*sys.argv[2:]])
LOCK_PY
fi
if [[ "$unattended" == true ]]; then
  python3 - "$root/.env" "$previous_version" "$VERSION" <<'AUTOMATIC_VERSION_PY'
import pathlib,re,sys
values=dict(line.split('=',1) for line in pathlib.Path(sys.argv[1]).read_text().splitlines() if '=' in line and not line.startswith('#'))
def order(value):
    match=re.fullmatch(r'v(\d+)\.(\d+)\.(\d+)(?:-(installtest|alpha|beta)\.(\d+)(?:\.(\d+))?)?',value)
    if not match:raise SystemExit('Unsupported installed version; automatic update refused.')
    return tuple(int(match[i]) for i in range(1, 4)) + (
        {None: 2, 'beta': 1, 'alpha': 0, 'installtest': 0}[match[4]],
        int(match[5] or 0), int(match[6] or 0),
    ), match[4] is not None
current=values.get('BIFROST_VERSION','');before,channel=order(current);after,target_channel=order(sys.argv[3])
if current!=sys.argv[2] or channel!=target_channel or after<=before:raise SystemExit('Installed version/channel changed or downgrade attempted; automatic update refused.')
AUTOMATIC_VERSION_PY
fi
scratch=$(mktemp -d)
checkpoint=''
update_exit(){
  local status=$?
  trap - EXIT
  if [[ $status -ne 0 && -n "$checkpoint" ]]; then
    python3 "$recovery_helper" failed --root "$root" >/dev/null || true
    printf '\nUpdate stopped. Retained checkpoint: %s/update-backups/%s\nReview the journal and recover explicitly; no database or volume was deleted.\n' "$root" "$checkpoint" >&2
  fi
  rm -rf -- "$scratch"
  exit "$status"
}
trap update_exit EXIT

report_local_progress(){
  [[ "$unattended" == true && -n "${BIFROST_LOCAL_UPDATE_ID:-}" ]] || return 0
  python3 -B "$root/scripts/local-panel-updates.py" stage "$BIFROST_LOCAL_UPDATE_ID" "$1" || true
}

report_linked_progress(){
  [[ "$unattended" == true ]] || return 0
  if [[ -n "${BIFROST_LOCAL_UPDATE_ID:-}" ]]; then report_local_progress "$1"; return 0; fi
  # 56.17 validates the bridge schema strictly. Its bounded diagnostics reason
  # accepts these stage markers without exposing any new authorization surface.
  # The caller's authenticated applying receipt ties each marker to the update.
  timeout 3s python3 -B - "$root" "$previous_version" "$VERSION" "$1" <<'LINKED_PROGRESS_PY' >/dev/null 2>&1 || true
import datetime, importlib.util, os, pathlib, stat, sys
root = pathlib.Path(sys.argv[1])
installed, target, stage = sys.argv[2:]
if stage not in {"downloading", "verifying", "staging-images", "checkpointing", "checkpoint-after-staging", "checkpoint-saved", "loading-images", "restarting"}:
    raise SystemExit(1)

def protected_file(path):
    info = path.lstat()
    return (path.resolve() == path and info.st_uid == os.getuid() and
            stat.S_ISREG(info.st_mode) and info.st_nlink == 1 and not info.st_mode & 0o022)

scripts = root / "scripts"
local_bridge = scripts / "linked-panel-updates.py"
for path in (local_bridge, scripts / "automatic-panel-updates.py", scripts / "update-recovery.py"):
    if not protected_file(path): raise SystemExit(1)
spec = importlib.util.spec_from_file_location("local_linked_updater", local_bridge)
bridge = importlib.util.module_from_spec(spec)
spec.loader.exec_module(bridge)
policy = bridge.read_json(root / "linked-update-policy.json")
receipt = bridge.read_json(root / "linked-update-receipt.json")
check = bridge.read_json(root / "linked-update-check.json")
if (policy.get("enabled") is not True or receipt.get("state") != "applying" or
        receipt.get("target") != target or check.get("event") != "started" or
        check.get("target") != target or check.get("installed") != installed or
        check.get("channel") != policy.get("channel")):
    raise SystemExit(0)
started_at = datetime.datetime.fromisoformat(check["at"]).timestamp() * 1000
if started_at < receipt["issuedAt"]: raise SystemExit(0)
actual, port = bridge.current_install(root)
if actual != installed: raise SystemExit(0)
token = bridge.read_json(root / "panel-updater/bridge.json")["token"]
cached = bridge.read_json(root / "linked-readiness.json")
diagnostics = dict(checkedAt=cached.get("checkedAt"), successfulAt=cached.get("successfulAt"),
                   reason="progress-" + stage, checkpoints=None)
bridge.exchange(port, token, installed, policy["channel"], target, receipt, diagnostics)
LINKED_PROGRESS_PY
}

base="https://github.com/troainc/Bifrost-Server-Manager-Public/releases/download/$VERSION"
bundle="bifrost-linux-amd64-$VERSION.tar.gz"
report_linked_progress downloading
fetch_release_asset "$bundle" "$scratch/$bundle"
fetch_release_asset SHA256SUMS "$scratch/SHA256SUMS"
report_linked_progress verifying
verify_signed_release "$scratch" "$bundle"
(cd "$scratch" && grep -F "  $bundle" SHA256SUMS | sha256sum --check --status) || fail 'Package checksum failed.'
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

recovery_helper="$scratch/package/scripts/update-recovery.py"
[[ -f "$recovery_helper" && ! -L "$recovery_helper" ]] || fail 'This candidate lacks authenticated update recovery. Use a newly reviewed matching release; the current installation was not changed.'

can_stage_images(){
  local current_images current_containers running_images=''
  local -a containers
  current_images=$(cd "$root" && docker compose config --images 2>/dev/null) || return 1
  [[ -n "$current_images" ]] || return 1
  current_containers=$(cd "$root" && docker compose ps --all --quiet 2>/dev/null) || return 1
  if [[ -n "$current_containers" ]]; then
    mapfile -t containers <<< "$current_containers"
    running_images=$(docker inspect --type container --format '{{.Config.Image}}' "${containers[@]}" 2>/dev/null) || return 1
  fi
  python3 - "$scratch/package/customer-images.tar" "$VERSION" "$current_images"$'\n'"$running_images" <<'STAGE_IMAGES_PY' 2>/dev/null
import json
import pathlib
import sys
import tarfile

archive_path, version, current_images = sys.argv[1:]
expected = {f"bifrost/{part}:{version}" for part in ("control-plane", "web", "postgres")}

def canonical(reference):
    reference = reference.split("@", 1)[0]
    for prefix in ("docker.io/", "index.docker.io/", "registry-1.docker.io/"):
        if reference.startswith(prefix):
            return reference.removeprefix(prefix)
    return reference

try:
    current = {canonical(line.strip()) for line in current_images.splitlines() if line.strip()}
    if not current or current & expected:
        raise ValueError("Candidate tags overlap the installed stack.")
    with tarfile.open(archive_path, "r:") as archive:
        metadata = {}
        for entry in archive:
            name = str(pathlib.PurePosixPath(entry.name))
            if name not in {"manifest.json", "index.json", "repositories"}:
                continue
            if name == "repositories" or name in metadata or not entry.isfile() or entry.size > 1024 * 1024:
                raise ValueError("Cannot establish all image tag destinations.")
            metadata[name] = json.load(archive.extractfile(entry))
        tags = [canonical(tag) for image in metadata["manifest.json"] for tag in image["RepoTags"]]
        if len(tags) != len(expected) or set(tags) != expected:
            raise ValueError("Unexpected Docker archive tags.")
        if "index.json" in metadata:
            refs = []
            for image in metadata["index.json"]["manifests"]:
                annotations = image["annotations"]
                ref = canonical(annotations["io.containerd.image.name"])
                alias = canonical(annotations["org.opencontainers.image.ref.name"])
                if alias not in {ref, version}:
                    raise ValueError("Unexpected OCI tag alias.")
                refs.append(ref)
            if len(refs) != len(expected) or set(refs) != expected:
                raise ValueError("Unexpected OCI archive tags.")
except (AttributeError, KeyError, OSError, TypeError, ValueError, tarfile.TarError):
    raise SystemExit(1)
STAGE_IMAGES_PY
}

load_verified_images(){
  run_task 'Load verified update images' docker load --input "$scratch/package/customer-images.tar"
  python3 - "$scratch/package/customer-images.tar" "$scratch/package/IMAGE-LOCK.json" <<'IMAGE_IDENTITY_PY'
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
}

test_intake=''
license_url=''
if [[ "$unattended" != true ]]; then
  read -r -p 'Enable license testing before completing your local review? [y/N, Enter keeps setting]: ' test_intake </dev/tty
  case "$test_intake" in ''|[Yy]|[Nn]) ;; *) fail 'Answer y or n for testing intake.';; esac
  read -r -p 'Master license HTTPS URL (Enter keeps existing configuration): ' license_url </dev/tty
  if [[ -n "$license_url" ]]; then
    read -r -p 'Public verification PEM file path (on this VM, readable by bifrost): ' key_file </dev/tty
  fi
fi

checkpoint_stage=checkpointing
if can_stage_images; then
  report_linked_progress staging-images
  load_verified_images
  checkpoint_stage=checkpoint-after-staging
fi
report_linked_progress "$checkpoint_stage"
checkpoint=$(python3 "$recovery_helper" begin --root "$root" --version "$VERSION") || fail 'Pre-update recovery checkpoint failed. Installation changes were refused.'
printf '\nAn encrypted database/configuration/key checkpoint is retained. Escrow secrets/update_recovery.key separately.\n'
printf '\nThis is a testing release. Qualified deployment review is still pending.\n'
if [[ -n "$test_intake" ]]; then
  test_value=false; [[ "$test_intake" != [Yy] ]] || test_value=true
  python3 - "$root/.env" "$test_value" <<'TEST_INTAKE_PY'
import pathlib,sys
p=pathlib.Path(sys.argv[1]);lines=[line for line in p.read_text().splitlines() if line.partition('=')[0]!='BIFROST_LICENSE_TEST_INTAKE']
p.write_text('\n'.join(lines+[f'BIFROST_LICENSE_TEST_INTAKE={sys.argv[2]}'])+'\n');p.chmod(0o600)
TEST_INTAKE_PY
fi
# The old panel bridge is down during the protected change window. The linked
# updater sends its final receipt once the replacement panel is healthy.
report_local_progress checkpoint-saved
if [[ "$checkpoint_stage" == checkpointing ]]; then report_local_progress loading-images; load_verified_images; fi
cd "$root"
backup="update-backups/$checkpoint"
python3 "$recovery_helper" applying --root "$root" >/dev/null
# Database volumes, passwords, signing keys and TLS certificate are preserved.
if [[ ! -e secrets/local-host-bootstrap.json ]]; then printf '{"enabled":false}\n' > secrets/local-host-bootstrap.json; chmod 0644 secrets/local-host-bootstrap.json; fi
[[ ! -L secrets/local-host-bootstrap.json ]] || fail 'Unsafe local Host bootstrap secret.'
[[ ! -L "$root/panel-updater" ]] || fail 'Unsafe linked panel updater directory.'
install -d -m 0755 "$root/panel-updater"
cp "$scratch/package/compose.yaml" compose.yaml
# Refresh the bundled catalog as part of the checkpointed release. Explicit
# operator catalog or trust changes remain in effect.
refresh_catalog=$(python3 - config "$scratch/package/config" <<'BUNDLED_CATALOG'
import base64, hashlib, json, pathlib, sys
current, candidate = map(pathlib.Path, sys.argv[1:])
fields = {'provisioning-catalog.json': 'catalogSha256', 'provisioning-trust.json': 'trustSha256'}

def files_match(folder):
    try:
        manifest = folder / 'catalog-release.json'
        if manifest.is_symlink() or not manifest.is_file() or manifest.stat().st_size > 65536:
            return False
        envelope = json.loads(manifest.read_bytes())
        payload = envelope["signedPayload"]
        data = json.loads(base64.b64decode(payload + "=" * (-len(payload) % 4), altchars=b"-_", validate=True))
        for name, field in fields.items():
            path = folder / name
            if path.is_symlink() or not path.is_file() or path.stat().st_size > 8 * 1024**2:
                return False
            if hashlib.sha256(path.read_bytes()).hexdigest() != data.get(field):
                return False
        return True
    except (OSError, ValueError, AttributeError, TypeError, KeyError):
        return False

print('yes' if files_match(current) and files_match(candidate) else 'no')
BUNDLED_CATALOG
)
for file in "$scratch/package/config"/*; do
  name=$(basename "$file")
  [[ "$name" != license-signing-public.pem || ! -s config/license-signing-public.pem ]] || continue
  # Local executable Blueprint approvals are preserved across releases.
  case "$name" in
    provisioning-catalog.json|provisioning-trust.json|catalog-release.json)
      [[ "$refresh_catalog" == yes || ! -e "config/$name" ]] || continue
      ;;
  esac
  cp "$file" "config/$name"
done
# Install only fixed-name updater support from the authenticated bundle.
if [[ -f "$scratch/package/scripts/update-recovery.py" ]]; then
  [[ ! -L "$root/scripts" && ! -L "$root/scripts/update-recovery.py" ]] || fail 'Unsafe recovery helper path.'
  install -d -m 0700 "$root/scripts"
  install -m 0600 "$scratch/package/scripts/update-recovery.py" "$root/scripts/update-recovery.py"
fi
if [[ -f "$scratch/package/scripts/automatic-panel-updates.py" ]]; then
  install -d -m 0700 "$root/scripts"
  [[ ! -L "$root/scripts" && ! -L "$root/scripts/automatic-panel-updates.py" ]] || fail 'Unsafe updater support path.'
  install -m 0600 "$scratch/package/scripts/automatic-panel-updates.py" "$root/scripts/automatic-panel-updates.py"
fi
if [[ -f "$scratch/package/scripts/local-panel-updates.py" ]]; then
  [[ ! -L "$root/scripts" && ! -L "$root/scripts/local-panel-updates.py" ]] || fail 'Unsafe local updater path.'
  install -m 0600 "$scratch/package/scripts/local-panel-updates.py" "$root/scripts/local-panel-updates.py"
fi
if [[ -f "$scratch/package/scripts/linked-panel-updates.py" ]]; then
  [[ ! -L "$root/scripts" && ! -L "$root/scripts/linked-panel-updates.py" ]] || fail 'Unsafe linked updater support path.'
  install -m 0600 "$scratch/package/scripts/linked-panel-updates.py" "$root/scripts/linked-panel-updates.py"
fi
cp "$scratch/package/IMAGE-LOCK.json" IMAGE-LOCK.json
python3 - .env "$VERSION" <<'PY'
import pathlib,sys
p=pathlib.Path(sys.argv[1]);lines=p.read_text().splitlines();version=sys.argv[2]
updates={'BIFROST_VERSION':version,'BIFROST_CONTROL_PLANE_IMAGE':f'bifrost/control-plane:{version}','BIFROST_WEB_IMAGE':f'bifrost/web:{version}'}
lines=[line for line in lines if line.partition('=')[0] not in updates]
p.write_text('\n'.join(lines+[f'{k}={v}' for k,v in updates.items()])+'\n')
PY
if [[ -n "$license_url" ]]; then
  python3 - "$root" "$license_url" "$key_file" <<'LICENSE_SETUP_PY'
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
fi
chmod 0644 config/license-signing-public.pem
docker compose config --quiet
report_local_progress restarting
run_task 'Apply update and check service health' docker compose up -d --wait --wait-timeout 180 --force-recreate migrate control-plane web https
python3 "$recovery_helper" complete --root "$root" >/dev/null
checkpoint=''
if [[ -f "$scratch/package/scripts/local-panel-updates.py" ]]; then
  python3 -B "$root/scripts/local-panel-updates.py" upgrade || printf 'Panel update service unavailable. Use the manual update command until it is configured.\n' >&2
fi
ui_step 'UPDATE COMPLETE' 'The updated panel is ready.'
printf '\nUpdated to %s. Your database, administrator and credentials were preserved.\nConfiguration backup: %s/%s\nLicense activation requires a reachable HTTPS licensing service and its matching public key.\n' "$VERSION" "$root" "$backup"
