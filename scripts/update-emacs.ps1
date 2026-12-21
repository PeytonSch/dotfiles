# update-emacs.ps1 - pull the test branch, copy the Doom config into place,
# run `doom sync`, and restart the Emacs daemon.
#
#   .\scripts\update-emacs.ps1                 # pull test, copy, sync, restart daemon
#   .\scripts\update-emacs.ps1 -Open           # ...and open a new Emacs frame
#   .\scripts\update-emacs.ps1 -Branch main    # use another branch
#   .\scripts\update-emacs.ps1 -NoPull         # use whatever is checked out right now
#
# Paths are guessed; override with -DoomDir / -EmacsBin if a guess is wrong.

param(
    [string]$Branch = "test",
    [string]$DoomDir = "",
    [string]$EmacsBin = "$env:USERPROFILE\Documents\emacs-30.2\bin",
    [switch]$NoPull,
    [switch]$NoSync,
    [switch]$NoRestart,
    [switch]$Open,
    [Alias("h")][switch]$Help
)

$usage = @"
update-emacs - pull the dotfiles test branch, copy the Doom config, doom sync, restart the daemon

Usage: update-emacs [options]

Options (PowerShell style: one dash, case-insensitive, unique prefixes work):
  -Branch <name>     Branch to pull (default: test)
  -NoPull            Skip git; use whatever is checked out
  -NoSync            Skip doom sync
  -NoRestart         Don't restart the Emacs daemon
  -Open              Open a new Emacs frame when done
  -DoomDir <path>    Doom config dir (default: auto-detect, e.g. ~\.doom.d)
  -EmacsBin <path>   Emacs bin dir (default: %USERPROFILE%\Documents\emacs-30.2\bin)
  -Help, -h, --help  Show this help

Examples:
  update-emacs                       # the normal test loop
  update-emacs -Open                 # same, then pop a frame
  update-emacs -Branch main          # go back to main's config
  update-emacs -NoPull -NoRestart    # just copy + sync local edits
  update-emacs -DoomDir C:\Users\me\.config\doom
"@

# --help / /? arrive as the first positional arg (Branch)
if ($Help -or $Branch -in @("--help", "-help", "/?", "/h")) {
    Write-Host $usage
    exit 0
}

$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
$src = Join-Path $repo "emacs\doom\.doom.d"

function Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function First-Existing($paths) { $paths | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1 }

# Emacs on PATH so doom and emacsclient can find it
if (Test-Path $EmacsBin) { $env:PATH = "$EmacsBin;$env:PATH" }

$homeDir = if ($env:HOME) { $env:HOME } else { $env:APPDATA }

# --- 1. pull ---------------------------------------------------------------
if (-not $NoPull) {
    Step "Pulling '$Branch' in $repo"
    git -C $repo fetch origin $Branch
    if ($LASTEXITCODE) { throw "git fetch failed" }
    git -C $repo checkout $Branch
    if ($LASTEXITCODE) { throw "git checkout failed (uncommitted changes?)" }
    git -C $repo pull --ff-only origin $Branch
    if ($LASTEXITCODE) { throw "git pull failed (local commits on '$Branch'? try: git reset --hard origin/$Branch)" }
}

# --- 2. copy config --------------------------------------------------------
if (-not $DoomDir) {
    $DoomDir = First-Existing @(
        $env:DOOMDIR,
        "$homeDir\.doom.d", "$homeDir\.config\doom",
        "$env:APPDATA\.doom.d", "$env:USERPROFILE\.doom.d"
    )
    if (-not $DoomDir) { $DoomDir = "$homeDir\.doom.d" }
}
Step "Copying $src -> $DoomDir"
if (Test-Path $DoomDir) {
    $backup = "$DoomDir.bak"
    if (Test-Path $backup) { Remove-Item -Recurse -Force $backup }
    Copy-Item -Recurse $DoomDir $backup
    Write-Host "    old config backed up to $backup"
} else {
    New-Item -ItemType Directory -Force $DoomDir | Out-Null
}
Copy-Item -Recurse -Force "$src\*" $DoomDir

# --- 3. doom sync ----------------------------------------------------------
if (-not $NoSync) {
    $doom = First-Existing @(
        "$homeDir\.config\emacs\bin\doom.ps1", "$homeDir\.emacs.d\bin\doom.ps1",
        "$homeDir\.config\emacs\bin\doom.cmd", "$homeDir\.emacs.d\bin\doom.cmd"
    )
    if (-not $doom) { throw "Couldn't find Doom's bin\doom under $homeDir (.config\emacs or .emacs.d)" }
    Step "doom sync ($doom)"
    $env:DOOMDIR = $DoomDir
    & $doom sync
    if ($LASTEXITCODE) { throw "doom sync failed" }
}

# --- 4. restart daemon -----------------------------------------------------
if (-not $NoRestart) {
    Step "Restarting the Emacs daemon"
    # no daemon running is fine; ignore emacsclient's complaint
    try { emacsclient -e "(kill-emacs)" 2>&1 | Out-Null } catch {}
    Start-Sleep -Seconds 1
    Start-Process runemacs -ArgumentList "--daemon" -WindowStyle Hidden
}

if ($Open) {
    Step "Opening a frame"
    Start-Process emacsclientw -ArgumentList '-c', '-n', '-a', '""'
}

Step "Done"
