# Installs EnergIA with a single command (Windows), from PowerShell:
#
#   irm https://raw.githubusercontent.com/darkxander/EnergIA/main/install.ps1 | iex
#
# What this script does, without administrator rights:
#   1. copies EnergIA into %LOCALAPPDATA%\Programs\EnergIA (with git if it is there,
#      otherwise by downloading the repository archive); run again, it updates this copy;
#   2. creates an "EnergIA" shortcut in the Start menu, which opens the dashboard in the
#      browser and adds an icon to the notification area (server-only mode).
# It does not install Python: Python 3.9 or later must already be there.
#
# To uninstall:   $env:ENERGIA_UNINSTALL = 1; irm <same address> | iex
# (or, from a downloaded copy:  powershell -ExecutionPolicy Bypass -File install.ps1 -Uninstall).
# The counters and the settings are not erased.
#
# Optional variables: ENERGIA_HOME (installation folder), ENERGIA_SHORTCUT_DIR (folder of
# the shortcut), ENERGIA_NO_SHORTCUT=1, ENERGIA_REPO (git repository), ENERGIA_ARCHIVE
# (.zip archive), ENERGIA_UNINSTALL=1.
#
# This file is plain ASCII on purpose: Windows PowerShell 5.1 misreads accented letters in
# a script without a byte-order mark. French texts get their accents from $e, $a, $u below.

param([switch]$Uninstall)

Set-StrictMode -Version 2
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue" # a progress bar makes downloads very slow in 5.1

$OnWindows = -not ((Test-Path variable:IsWindows) -and -not $IsWindows) # 5.1 has no $IsWindows
$Local = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { Join-Path $HOME ".local/share" }
$Roaming = if ($env:APPDATA) { $env:APPDATA } else { Join-Path $HOME ".config" }
$HomeDir = if ($env:ENERGIA_HOME) { $env:ENERGIA_HOME } else { Join-Path (Join-Path $Local "Programs") "EnergIA" }
$ShortcutDir = if ($env:ENERGIA_SHORTCUT_DIR) { $env:ENERGIA_SHORTCUT_DIR } else { Join-Path $Roaming "Microsoft\Windows\Start Menu\Programs" }
$Shortcut = Join-Path $ShortcutDir "EnergIA.lnk"
$Repo = if ($env:ENERGIA_REPO) { $env:ENERGIA_REPO } else { "https://github.com/darkxander/EnergIA.git" }
$Archive = if ($env:ENERGIA_ARCHIVE) { $env:ENERGIA_ARCHIVE } else { "https://github.com/darkxander/EnergIA/archive/refs/heads/main.zip" }
$Script = Join-Path $HomeDir "EnergIA.py"

$French = (Get-UICulture).Name -like "fr*"
$e = [string][char]0xE9 # e acute
$a = [string][char]0xE0 # a grave
$u = [string][char]0xF9 # u grave

# Say "French text" "English text"
function Say([string]$fr, [string]$en) {
  if ($French) { Write-Host $fr } else { Write-Host $en }
}

function Fail([string]$fr, [string]$en) {
  if ($French) { throw "Erreur : $fr" } else { throw "Error: $en" }
}

# Only deletes a folder that really is a copy of EnergIA.
function Test-Ours([string]$dir) {
  (Test-Path (Join-Path $dir "EnergIA.py") -PathType Leaf) -and
    (Test-Path (Join-Path $dir "menubar") -PathType Container) -and
    (Test-Path (Join-Path $dir "index.html") -PathType Leaf)
}

# The shortcut's target and arguments, or $null (not on Windows, or unreadable).
function Get-ShortcutTarget([string]$path) {
  if (-not $OnWindows -or -not (Test-Path $path)) { return $null }
  try {
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut($path)
    return "$($link.TargetPath) $($link.Arguments)"
  } catch { return $null }
}

function Uninstall-EnergIA {
  $target = Get-ShortcutTarget $Shortcut
  if ($target -and $target.Contains($Script)) {
    Remove-Item -LiteralPath $Shortcut -Force
    Say "Raccourci retir${e} : $Shortcut" "Shortcut removed: $Shortcut"
  }
  if (Test-Path $HomeDir) {
    if (-not (Test-Ours $HomeDir)) {
      Fail "$HomeDir ne ressemble pas ${a} une copie d'EnergIA : rien n'est supprim${e}." `
        "$HomeDir does not look like a copy of EnergIA: nothing is deleted."
    }
    Remove-Item -LiteralPath $HomeDir -Recurse -Force
    Say "Dossier supprim${e} : $HomeDir" "Folder deleted: $HomeDir"
  }
  Say "EnergIA est d${e}sinstall${e}e. Les compteurs et les r${e}glages sont conserv${e}s." `
    "EnergIA is uninstalled. Counters and settings are kept."
}

# ---------- Python ----------

# The path of a Python 3.9 or later, or $null. The "python" that Windows ships without
# Python is a stub that opens the Store: it fails this check like any missing program.
function Find-Python {
  foreach ($candidate in @(@("py", "-3"), @("python"), @("python3"))) {
    $name = $candidate[0]
    $first = @($candidate | Select-Object -Skip 1)
    if (-not (Get-Command $name -ErrorAction SilentlyContinue)) { continue }
    try {
      $code = "import sys; print(sys.executable) if sys.version_info >= (3, 9) else sys.exit(1)"
      $found = & $name @first -c $code 2>$null
      if ($LASTEXITCODE -eq 0 -and $found) { return ([string]@($found)[-1]).Trim() }
    } catch { }
  }
  return $null
}

# ---------- The files ----------

function Install-Files {
  if (Test-Path (Join-Path $HomeDir ".git")) {
    Say "Mise ${a} jour d'EnergIA dans $HomeDir..." "Updating EnergIA in $HomeDir..."
    & git -C $HomeDir pull --ff-only --quiet
    if ($LASTEXITCODE -ne 0) { Fail "la mise ${a} jour avec git a ${e}chou${e}." "the update with git failed." }
    return
  }
  if (Test-Path $HomeDir) {
    if (-not (Test-Ours $HomeDir)) {
      Fail "$HomeDir existe d${e}j${a} et n'est pas une copie d'EnergIA." "$HomeDir already exists and is not a copy of EnergIA."
    }
    Remove-Item -LiteralPath $HomeDir -Recurse -Force
  }
  Say "Installation d'EnergIA dans $HomeDir..." "Installing EnergIA in $HomeDir..."
  $parent = Split-Path -Parent $HomeDir
  New-Item -ItemType Directory -Force -Path $parent | Out-Null
  if (Get-Command git -ErrorAction SilentlyContinue) {
    & git clone --depth 1 --quiet $Repo $HomeDir
    if ($LASTEXITCODE -ne 0) { Fail "la copie avec git a ${e}chou${e}." "the copy with git failed." }
    return
  }
  # Without git: download the repository archive and extract it next to the target.
  $work = Join-Path $parent ("EnergIA-install-" + [guid]::NewGuid().ToString("N"))
  New-Item -ItemType Directory -Path $work | Out-Null
  try {
    $zip = Join-Path $work "EnergIA.zip"
    Invoke-WebRequest -Uri $Archive -OutFile $zip -UseBasicParsing
    Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $work "files")
    # The archive puts everything in one "EnergIA-main" folder: that folder becomes ours.
    $inner = @(Get-ChildItem -LiteralPath (Join-Path $work "files") -Directory)
    if ($inner.Count -ne 1 -or -not (Test-Ours $inner[0].FullName)) {
      Fail "l'archive t${e}l${e}charg${e}e n'est pas une copie d'EnergIA." "the downloaded archive is not a copy of EnergIA."
    }
    Move-Item -LiteralPath $inner[0].FullName -Destination $HomeDir
  } finally {
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
  }
}

# ---------- The Start menu shortcut ----------

function Install-Shortcut([string]$python) {
  if ($env:ENERGIA_NO_SHORTCUT -eq "1" -or -not $OnWindows) { return $false }
  # pythonw runs without a console window; the notification-area icon is how one quits.
  $windowed = Join-Path (Split-Path -Parent $python) "pythonw.exe"
  if (-not (Test-Path $windowed)) { $windowed = $python }
  New-Item -ItemType Directory -Force -Path $ShortcutDir | Out-Null
  $link = (New-Object -ComObject WScript.Shell).CreateShortcut($Shortcut)
  $link.TargetPath = $windowed
  $link.Arguments = "`"$Script`" --serve"
  $link.WorkingDirectory = $HomeDir
  $link.IconLocation = (Join-Path $HomeDir "menubar\energia.ico")
  $link.Description = "EnergIA"
  $link.Save()
  Say "Raccourci cr${e}${e} dans le menu D${e}marrer : $Shortcut" "Shortcut created in the Start menu: $Shortcut"
  return $true
}

# ---------- Main ----------

function Install-EnergIA {
  # GitHub refuses the old protocols that Windows PowerShell 5.1 may still default to.
  try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
  $python = Find-Python
  if (-not $python) {
    Fail "Python 3.9 ou plus r${e}cent est introuvable. Installez-le depuis https://www.python.org/downloads/ (ou : winget install Python.Python.3.13), rouvrez PowerShell, puis relancez." `
      "Python 3.9 or later was not found. Install it from https://www.python.org/downloads/ (or: winget install Python.Python.3.13), reopen PowerShell, then run this again."
  }
  Install-Files
  if (-not (Test-Ours $HomeDir)) { Fail "l'installation dans $HomeDir est incompl${e}te." "the installation in $HomeDir is incomplete." }
  if (Install-Shortcut $python) {
    Say "EnergIA est install${e}e. Ouvrez-la depuis le menu D${e}marrer : EnergIA" "EnergIA is installed. Open it from the Start menu: EnergIA"
  } else {
    Say "EnergIA est install${e}e. Pour ouvrir le tableau de bord :" "EnergIA is installed. To open the dashboard:"
    Write-Host "  `"$python`" `"$Script`" --serve"
  }
}

try {
  if ($Uninstall -or $env:ENERGIA_UNINSTALL -eq "1") { Uninstall-EnergIA } else { Install-EnergIA }
} catch {
  # No "exit" here: piped into iex, it would close the user's PowerShell window.
  Write-Host $_.Exception.Message -ForegroundColor Red
  $global:LASTEXITCODE = 1
  if ($PSCommandPath) { exit 1 } # run from a file: the exit code tells the caller
}
