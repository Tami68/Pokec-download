:<<"::WINDOWS"
@echo off
rem ===== Pokec installer: one file for Windows, macOS and Linux =====
rem Windows: double-click this file. macOS / Linux: run it with bash (see README).
setlocal
set "POKEC_SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=[IO.File]::ReadAllText($env:POKEC_SELF); iex $s.Substring($s.IndexOf('##POWER'+'SHELL##'))"
echo.
pause
exit /b
::WINDOWS
# ===================== macOS / Linux (bash) =====================
set -u
REPO="Tami68/Pokec-download"
ADDON="Pokec"
FLAVOR="_forever_"

say()  { printf '%s\n' "$*"; }
die()  { printf '\nERROR: %s\n' "$*" >&2; exit 1; }
ask()  { REPLY=""; if [ -r /dev/tty ]; then printf '%s' "$1" >/dev/tty; read -r REPLY </dev/tty || REPLY=""; fi; }

say ""
say "=== $ADDON installer ==="

case "$(uname -s)" in
  Darwin) OS=mac ;;
  Linux)  OS=linux ;;
  MINGW*|MSYS*|CYGWIN*) die "On Windows just double-click install-pokec.cmd." ;;
  *) die "Unsupported system: $(uname -s)" ;;
esac

FOUND=()
add_root() {  # $1 = a World of Warcraft folder; kept only when it has the _forever_ folder
  [ -d "$1/$FLAVOR" ] || return 0
  local real f
  real="$(cd "$1" && pwd -P)" || return 0
  for f in ${FOUND[@]+"${FOUND[@]}"}; do [ "$f" = "$real" ] && return 0; done
  FOUND+=("$real")
}

# Turns what the player typed or picked (WoW folder, _forever_ folder or AddOns folder) into the _forever_ folder.
to_flavor_dir() {
  local p="$1"
  p="${p%"${p##*[![:space:]]}"}"; p="${p#"${p%%[![:space:]]*}"}"       # trim spaces
  p="${p#\"}"; p="${p%\"}"; p="${p#\'}"; p="${p%\'}"                    # strip quotes
  p="${p//\\ / }"                                                      # Finder drag & drop escapes spaces
  case "$p" in "~"*) p="$HOME${p#\~}" ;; esac
  p="${p%/}"
  [ -d "$p" ] || return 1
  case "$(basename "$p")" in
    AddOns)    p="$(dirname "$(dirname "$p")")" ;;
    Interface) p="$(dirname "$p")" ;;
  esac
  if [ "$(basename "$p")" = "$FLAVOR" ]; then printf '%s' "$p"; return 0; fi
  if [ -d "$p/$FLAVOR" ]; then printf '%s' "$p/$FLAVOR"; return 0; fi
  return 1
}

pick_folder() {  # folder picker window when there is one; prints the chosen path
  if [ "$OS" = mac ]; then
    osascript -e 'POSIX path of (choose folder with prompt "Choose your World of Warcraft folder")' 2>/dev/null
  elif command -v zenity >/dev/null 2>&1; then
    zenity --file-selection --directory --title="Choose your World of Warcraft folder" 2>/dev/null
  elif command -v kdialog >/dev/null 2>&1; then
    kdialog --getexistingdirectory "$HOME" --title "Choose your World of Warcraft folder" 2>/dev/null
  else
    return 2
  fi
}

# ---------- 1. find World of Warcraft ----------
say "Looking for World of Warcraft ($FLAVOR)..."
if [ "$OS" = mac ]; then
  for d in "/Applications/World of Warcraft" "$HOME/Applications/World of Warcraft" \
           /Volumes/*/"World of Warcraft" /Volumes/*/Applications/"World of Warcraft" /Volumes/*/Games/"World of Warcraft"; do
    add_root "$d"
  done
else
  for pfx in "$HOME/.wine" "$HOME"/.wine* "$HOME/Games"/* "$HOME/Games/Heroic/Prefixes"/* "$HOME/.local/share/wineprefixes"/* \
             "$HOME/.local/share/lutris/prefixes"/* \
             "$HOME/.local/share/bottles/bottles"/* "$HOME/.var/app/com.usebottles.bottles/data/bottles/bottles"/* \
             "$HOME/.local/share/Steam/steamapps/compatdata"/*/pfx "$HOME/.steam/steam/steamapps/compatdata"/*/pfx \
             "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/compatdata"/*/pfx; do
    [ -d "$pfx/drive_c" ] || continue
    for d in "$pfx/drive_c/Program Files (x86)/World of Warcraft" "$pfx/drive_c/Program Files/World of Warcraft" \
             "$pfx/drive_c/World of Warcraft" "$pfx/drive_c/Games/World of Warcraft"; do
      add_root "$d"
    done
  done
  for m in /mnt/* /media/"$USER"/* /run/media/"$USER"/*; do   # Windows disks mounted in Linux
    for d in "$m/Program Files (x86)/World of Warcraft" "$m/Program Files/World of Warcraft" "$m/World of Warcraft" "$m/Games/World of Warcraft"; do
      add_root "$d"
    done
  done
fi

if [ ${#FOUND[@]} -eq 0 ]; then
  say "Not in the usual places, searching your home folder (can take a minute)..."
  while IFS= read -r hit; do
    add_root "$(dirname "$hit")"
  done < <(find "$HOME" -maxdepth 8 -type d -name "$FLAVOR" -path "*World of Warcraft/$FLAVOR" 2>/dev/null)
fi

FLAVOR_DIR=""
if [ ${#FOUND[@]} -eq 1 ]; then
  FLAVOR_DIR="${FOUND[0]}/$FLAVOR"
  say "Found: ${FOUND[0]}"
elif [ ${#FOUND[@]} -gt 1 ]; then
  say "Found more World of Warcraft folders:"
  i=1; for f in "${FOUND[@]}"; do say "  $i) $f"; i=$((i+1)); done
  ask "Which one? Type the number and press Enter: "
  case "$REPLY" in ''|*[!0-9]*) die "No folder chosen." ;; esac
  [ "$REPLY" -ge 1 ] && [ "$REPLY" -le ${#FOUND[@]} ] || die "There is no number $REPLY."
  FLAVOR_DIR="${FOUND[$((REPLY-1))]}/$FLAVOR"
else
  say "World of Warcraft was not found automatically."
  ask "Paste (or drag here) your World of Warcraft folder and press Enter, or just press Enter to pick it in a window: "
  if [ -z "$REPLY" ]; then
    REPLY="$(pick_folder)"; rc=$?
    [ $rc -eq 2 ] && die "No folder picker available. Run the installer again and paste the path."
  fi
  [ -n "$REPLY" ] || die "No folder chosen."
  FLAVOR_DIR="$(to_flavor_dir "$REPLY")" || die "No '$FLAVOR' folder in: $REPLY  (start the game once through Battle.net, then try again)"
fi

ADDONS_DIR="$FLAVOR_DIR/Interface/AddOns"
mkdir -p "$ADDONS_DIR" 2>/dev/null || die "Cannot create $ADDONS_DIR (no permission). Try: sudo bash install-pokec.cmd"
[ -w "$ADDONS_DIR" ] || die "No permission to write into $ADDONS_DIR. Try: sudo bash install-pokec.cmd"

# ---------- 2. download the newest version ----------
if command -v curl >/dev/null 2>&1; then
  fetch()    { curl -fsSL -H "User-Agent: pokec-installer" "$1"; }
  download() { curl -fL --progress-bar -H "User-Agent: pokec-installer" -o "$2" "$1"; }
elif command -v wget >/dev/null 2>&1; then
  fetch()    { wget -qO- --header="User-Agent: pokec-installer" "$1"; }
  download() { wget -q --show-progress --header="User-Agent: pokec-installer" -O "$2" "$1"; }
else
  die "Neither curl nor wget is installed."
fi

say "Checking the newest $ADDON version..."
JSON="$(fetch "https://api.github.com/repos/$REPO/releases/latest")" || die "Cannot reach GitHub (https://github.com/$REPO/releases)."
TAG="$(printf '%s' "$JSON" | grep -o '"tag_name": *"[^"]*"' | head -1 | sed 's/.*"\([^"]*\)"$/\1/')"
URL="$(printf '%s' "$JSON" | grep -o '"browser_download_url": *"[^"]*/'"$ADDON"'[^"/]*\.zip"' | head -1 | sed 's/.*"\(https[^"]*\)"$/\1/')"
[ -n "$URL" ] || die "The newest release has no $ADDON zip (https://github.com/$REPO/releases)."

TMP="$(mktemp -d 2>/dev/null || mktemp -d -t pokec)" || die "Cannot create a temporary folder."
trap 'rm -rf "$TMP"' EXIT
say "Downloading $ADDON $TAG..."
download "$URL" "$TMP/$ADDON.zip" || die "Download failed: $URL"

mkdir -p "$TMP/x"
if command -v unzip >/dev/null 2>&1; then
  unzip -q "$TMP/$ADDON.zip" -d "$TMP/x" || die "Cannot unpack the zip."
elif command -v bsdtar >/dev/null 2>&1; then
  bsdtar -xf "$TMP/$ADDON.zip" -C "$TMP/x" || die "Cannot unpack the zip."
elif command -v python3 >/dev/null 2>&1; then
  python3 -m zipfile -e "$TMP/$ADDON.zip" "$TMP/x" || die "Cannot unpack the zip."
else
  die "Nothing to unpack a zip with: install 'unzip' and run the installer again."
fi
[ -f "$TMP/x/$ADDON/$ADDON.toc" ] || die "The downloaded zip does not contain $ADDON/$ADDON.toc."

# ---------- 3. install ----------
TARGET="$ADDONS_DIR/$ADDON"
if [ -d "$TARGET" ]; then
  say "Replacing the old $ADDON (your settings and conversations stay, they are saved in the WTF folder)."
  rm -rf "$TARGET" || die "Cannot remove the old $TARGET."
fi
cp -R "$TMP/x/$ADDON" "$ADDONS_DIR/" || die "Cannot copy $ADDON into $ADDONS_DIR."

VER="$(sed -n 's/^## Version:[[:space:]]*//p' "$TARGET/$ADDON.toc" | tr -d '\r' | head -1)"
say ""
say "Done: $ADDON $VER is installed in"
say "  $TARGET"
say "Restart World of Warcraft (if it is running) and type /pokec in the game."
exit 0

##POWERSHELL##
# ===================== Windows (PowerShell) =====================
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$Repo = 'Tami68/Pokec-download'
$Addon = 'Pokec'
$Flavor = '_forever_'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}

function Fail($msg) { Write-Host ''; Write-Host "ERROR: $msg" -ForegroundColor Red; exit 1 }

Write-Host ''
Write-Host "=== $Addon installer ==="

$found = New-Object System.Collections.Generic.List[string]
function Add-Root($dir) {
  if (-not $dir) { return }
  $dir = "$dir".Trim().TrimEnd('\')
  if ((Split-Path $dir -Leaf) -match '^_.+_$') { $dir = Split-Path $dir -Parent }   # registry points at _retail_ / _classic_
  if (-not (Test-Path -LiteralPath (Join-Path $dir $Flavor) -PathType Container)) { return }
  $full = (Resolve-Path -LiteralPath $dir).ProviderPath.TrimEnd('\')
  if (-not $found.Contains($full)) { $found.Add($full) }
}

# Turns what the player typed or picked (WoW folder, _forever_ folder or AddOns folder) into the _forever_ folder.
function Get-FlavorDir($p) {
  $p = "$p".Trim().Trim('"').Trim("'").TrimEnd('\')
  if (-not $p -or -not (Test-Path -LiteralPath $p -PathType Container)) { return $null }
  $leaf = Split-Path $p -Leaf
  if ($leaf -eq 'AddOns') { $p = Split-Path (Split-Path $p -Parent) -Parent }
  elseif ($leaf -eq 'Interface') { $p = Split-Path $p -Parent }
  if ((Split-Path $p -Leaf) -eq $Flavor) { return $p }
  if (Test-Path -LiteralPath (Join-Path $p $Flavor) -PathType Container) { return (Join-Path $p $Flavor) }
  return $null
}

# ---------- 1. find World of Warcraft ----------
Write-Host "Looking for World of Warcraft ($Flavor)..."
$regKeys = @(
  'HKLM:\SOFTWARE\WOW6432Node\Blizzard Entertainment\World of Warcraft',
  'HKLM:\SOFTWARE\Blizzard Entertainment\World of Warcraft',
  'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\World of Warcraft',
  'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\World of Warcraft'
)
foreach ($k in $regKeys) {
  $p = Get-ItemProperty -LiteralPath $k -ErrorAction SilentlyContinue
  if ($p) { Add-Root $p.InstallPath; Add-Root $p.InstallLocation }
}
$drives = @(Get-PSDrive -PSProvider FileSystem -ErrorAction SilentlyContinue | Where-Object { $_.Root -match '^[A-Za-z]:\\$' } | ForEach-Object { $_.Root })
foreach ($r in $drives) {
  foreach ($sub in 'Program Files (x86)\World of Warcraft', 'Program Files\World of Warcraft', 'World of Warcraft',
                   'Games\World of Warcraft', 'Blizzard\World of Warcraft', 'Battle.net\World of Warcraft') {
    try { Add-Root (Join-Path $r $sub) } catch {}
  }
}

if ($found.Count -eq 0) {
  Write-Host 'Not in the usual places, searching your disks (can take a minute)...'
  $fixed = @(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction SilentlyContinue | ForEach-Object { $_.DeviceID + '\' })
  foreach ($r in $fixed) {
    Get-ChildItem -LiteralPath $r -Directory -Recurse -Depth 4 -Filter $Flavor -ErrorAction SilentlyContinue |
      Where-Object { (Split-Path $_.FullName -Parent | Split-Path -Leaf) -eq 'World of Warcraft' } |
      ForEach-Object { Add-Root (Split-Path $_.FullName -Parent) }
  }
}

$flavorDir = $null
if ($found.Count -eq 1) {
  $flavorDir = Join-Path $found[0] $Flavor
  Write-Host "Found: $($found[0])"
} elseif ($found.Count -gt 1) {
  Write-Host 'Found more World of Warcraft folders:'
  for ($i = 0; $i -lt $found.Count; $i++) { Write-Host ("  {0}) {1}" -f ($i + 1), $found[$i]) }
  $n = Read-Host 'Which one? Type the number and press Enter'
  $num = 0
  if (-not [int]::TryParse($n, [ref]$num) -or $num -lt 1 -or $num -gt $found.Count) { Fail 'No folder chosen.' }
  $flavorDir = Join-Path $found[$num - 1] $Flavor
} else {
  Write-Host 'World of Warcraft was not found automatically.'
  $answer = Read-Host 'Paste your World of Warcraft folder and press Enter, or just press Enter to pick it in a window'
  if (-not $answer) {
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = 'Choose your World of Warcraft folder'
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { Fail 'No folder chosen.' }
    $answer = $dlg.SelectedPath
  }
  $flavorDir = Get-FlavorDir $answer
  if (-not $flavorDir) { Fail "No '$Flavor' folder in: $answer  (start the game once through Battle.net, then try again)" }
}

$addonsDir = Join-Path $flavorDir 'Interface\AddOns'
try { New-Item -ItemType Directory -Force -Path $addonsDir | Out-Null }
catch { Fail "Cannot create $addonsDir. Right-click install-pokec.cmd and choose 'Run as administrator'." }

# ---------- 2. download the newest version ----------
$headers = @{ 'User-Agent' = 'pokec-installer' }
Write-Host "Checking the newest $Addon version..."
try { $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" -Headers $headers }
catch { Fail "Cannot reach GitHub (https://github.com/$Repo/releases): $($_.Exception.Message)" }
$asset = $rel.assets | Where-Object { $_.name -like "$Addon*.zip" } | Select-Object -First 1
if (-not $asset) { Fail "The newest release has no $Addon zip (https://github.com/$Repo/releases)." }

$tmp = Join-Path ([IO.Path]::GetTempPath()) ("pokec-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
  Write-Host "Downloading $Addon $($rel.tag_name)..."
  $zip = Join-Path $tmp "$Addon.zip"
  try { Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip -Headers $headers -UseBasicParsing }
  catch { Fail "Download failed: $($asset.browser_download_url)" }
  $x = Join-Path $tmp 'x'
  Expand-Archive -LiteralPath $zip -DestinationPath $x -Force
  $src = Join-Path $x $Addon
  if (-not (Test-Path -LiteralPath (Join-Path $src "$Addon.toc"))) { Fail "The downloaded zip does not contain $Addon\$Addon.toc." }

  # ---------- 3. install ----------
  $target = Join-Path $addonsDir $Addon
  try {
    if (Test-Path -LiteralPath $target) {
      Write-Host "Replacing the old $Addon (your settings and conversations stay, they are saved in the WTF folder)."
      Remove-Item -LiteralPath $target -Recurse -Force
    }
    Copy-Item -LiteralPath $src -Destination $addonsDir -Recurse -Force
  } catch {
    Fail "Cannot write into $addonsDir ($($_.Exception.Message)). Close the game, or right-click install-pokec.cmd and choose 'Run as administrator'."
  }

  $ver = (Select-String -LiteralPath (Join-Path $target "$Addon.toc") -Pattern '^## Version:\s*(.+)$' | Select-Object -First 1).Matches[0].Groups[1].Value.Trim()
  Write-Host ''
  Write-Host "Done: $Addon $ver is installed in" -ForegroundColor Green
  Write-Host "  $target"
  Write-Host 'Restart World of Warcraft (if it is running) and type /pokec in the game.'
} finally {
  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
exit 0
