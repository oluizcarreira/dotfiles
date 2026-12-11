# Run in Windows PowerShell or PowerShell 7, without elevation unless IT requires it.
$ErrorActionPreference = 'Stop'
$profileSource = Join-Path $PSScriptRoot 'Microsoft.PowerShell_profile.ps1'
$theme = Join-Path $PSScriptRoot 'theme.omp.json'
if (!(Test-Path $profileSource) -or !(Test-Path $theme)) { throw 'Missing windows profile or theme.' }
if (!(Get-Command winget -ErrorAction SilentlyContinue)) { throw 'WinGet is required.' }
$packages = @('Microsoft.PowerShell','Git.Git','JanDeDobbeleer.OhMyPosh','jdx.mise','astral-sh.uv','eza-community.eza','sharkdp.bat','junegunn.fzf','BurntSushi.ripgrep.MSVC','sharkdp.fd','jqlang.jq','SQLite.SQLite')
$failed = @()
foreach ($id in $packages) {
    Write-Host "Installing/checking $id"
    winget install --id $id --exact --source winget --accept-package-agreements --accept-source-agreements --disable-interactivity --no-upgrade
    if ($LASTEXITCODE -ne 0) { $failed += $id }
}
$pwsh = (Get-Command pwsh -ErrorAction SilentlyContinue).Source
if (!$pwsh) { $pwsh = Join-Path $env:ProgramFiles 'PowerShell\7\pwsh.exe' }
if (!(Test-Path $pwsh)) { throw 'PowerShell 7 not found. Reopen terminal and rerun.' }
$profilePath = & $pwsh -NoProfile -Command '$PROFILE.CurrentUserAllHosts'
if ($LASTEXITCODE -ne 0 -or !$profilePath) { throw 'Cannot resolve PowerShell profile.' }
New-Item -ItemType Directory -Force -Path (Split-Path $profilePath) | Out-Null
$loader = ". '$($profileSource.Replace("'", "''"))'"
if (Test-Path $profilePath) {
    $existing = Get-Content $profilePath -Raw
    if (!$existing.Contains($loader)) {
        Copy-Item $profilePath "$profilePath.backup-$(Get-Date -Format yyyyMMdd-HHmmss)"
        Add-Content -Path $profilePath -Value "`n$loader" -Encoding utf8
    }
} else { Set-Content -Path $profilePath -Value $loader -Encoding utf8 }
& $pwsh -NoProfile -Command 'if (-not (Get-Module -ListAvailable PSFzf)) { Install-Module PSFzf -Scope CurrentUser -Repository PSGallery -Force -ErrorAction Stop }'
if ($LASTEXITCODE -ne 0) { Write-Warning 'PSFzf installation failed; profile will work without it.' }
if ($failed.Count) { Write-Warning "Check WinGet results for: $($failed -join ', ')" }
Write-Host 'Open a new PowerShell 7 tab. Git identity is intentionally unchanged.'

# Install Meslo fonts for the current Windows user.
$fontDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
New-Item -ItemType Directory -Force -Path $fontDir | Out-Null
$fontKey = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
New-Item -Path $fontKey -Force | Out-Null
foreach ($style in @('Regular','Bold','Italic','Bold Italic')) {
    $name = "MesloLGS NF $style.ttf"
    $dest = Join-Path $fontDir $name
    if (!(Test-Path $dest)) {
        $url = 'https://github.com/romkatv/powerlevel10k-media/raw/master/' + [uri]::EscapeDataString($name)
        Invoke-WebRequest -Uri $url -OutFile "$dest.tmp"
        Move-Item "$dest.tmp" $dest -Force
    }
    New-ItemProperty -Path $fontKey -Name "MesloLGS NF $style (TrueType)" -Value $dest -PropertyType String -Force | Out-Null
}
Write-Host 'Select MesloLGS NF in Windows Terminal; sign out and back in if needed.'
