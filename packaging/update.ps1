param([version]$Installed, [int]$AppId)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
function Show-Notice([string]$Text) {
    [void][Windows.Forms.MessageBox]::Show($Text, 'CanvasPDF Update')
}
$lock = New-Object Threading.Mutex($false, 'Local\CanvasPDFUpdate')
if (!$lock.WaitOne(0)) { Show-Notice 'An update is already in progress.'; exit }
$work = $null
$backup = $null
try {
    $app = Get-Process -Id $AppId
    $exe = Join-Path $PSScriptRoot 'CanvasPDF.exe'
    if ($app.Path -ne $exe) { throw 'Cannot identify the running CanvasPDF window.' }
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $repo = 'haider-9/PDF-Optimised'
    $release = Invoke-RestMethod "https://api.github.com/repos/$repo/releases/latest" -TimeoutSec 30
    $tag = $release.tag_name
    if ($tag -notmatch '^v[0-9]+\.[0-9]+\.[0-9]+$') { throw 'Unexpected release version.' }
    if ([version]$tag.Substring(1) -le $Installed) {
        Show-Notice "CanvasPDF $Installed is up to date."
        return
    }
    $name = 'CanvasPDF-windows-x64.zip'
    $asset = $release.assets | Where-Object name -eq $name
    if ($asset.digest -notmatch '^sha256:[a-f0-9]{64}$') { throw 'No verified Windows package is available yet.' }
    if ([Windows.Forms.MessageBox]::Show("Download CanvasPDF $tag now? You can keep working until it is ready.", 'CanvasPDF Update', 'YesNo') -ne 'Yes') { return }
    $work = Join-Path $PSScriptRoot ('.update-' + [guid]::NewGuid())
    [void](New-Item -ItemType Directory -Path $work)
    $zip = Join-Path $work 'release.zip'
    $stage = Join-Path $work 'new'
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest "https://github.com/$repo/releases/download/$tag/$name" -UseBasicParsing -OutFile $zip -TimeoutSec 600
    if ("sha256:$((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash)" -ne $asset.digest) {
        throw 'The downloaded package failed verification.'
    }
    Expand-Archive -LiteralPath $zip -DestinationPath $stage
    foreach ($file in 'CanvasPDF.exe','update.ps1','platforms\qwindows.dll') {
        if (!(Test-Path -LiteralPath (Join-Path $stage $file) -PathType Leaf)) { throw 'Incomplete update package.' }
    }
    if ($app.HasExited) { return }
    if ([Windows.Forms.MessageBox]::Show("Install $tag and restart CanvasPDF? Unsaved pins and drawings will be lost.", 'CanvasPDF Update', 'YesNo', 'Warning', 'Button2') -ne 'Yes') { return }
    if (!$app.CloseMainWindow() -or !$app.WaitForExit(15000)) { throw 'Could not close CanvasPDF. Update cancelled.' }

    # Replace only files shipped in the package. Keep the originals until restart.
    $backup = Join-Path $work 'old'
    $changed = New-Object Collections.Stack
    try {
        foreach ($file in Get-ChildItem -LiteralPath $stage -File -Recurse) {
            $relative = $file.FullName.Substring($stage.Length + 1)
            $target = Join-Path $PSScriptRoot $relative
            $old = Join-Path $backup $relative
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
            if ([IO.File]::Exists($target)) {
                [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($old))
                [IO.File]::Move($target, $old)
            }
            $changed.Push($relative)
            [IO.File]::Move($file.FullName, $target)
        }
        Start-Process -FilePath $exe -WorkingDirectory $PSScriptRoot
    } catch {
        $failure = $_
        while ($changed.Count) {
            $relative = $changed.Pop()
            $target = Join-Path $PSScriptRoot $relative
            $old = Join-Path $backup $relative
            [IO.File]::Delete($target)
            if ([IO.File]::Exists($old)) { [IO.File]::Move($old, $target) }
        }
        $backup = $null
        Start-Process -FilePath $exe -WorkingDirectory $PSScriptRoot
        throw $failure
    }
    $backup = $null
} catch {
    $detail = $_.Exception.Message
    if ($backup) { $detail += "`nOriginal files retained in $backup" }
    Show-Notice "Update failed. $detail"
} finally {
    if ($work -and !$backup) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
    $lock.ReleaseMutex()
    $lock.Dispose()
}
