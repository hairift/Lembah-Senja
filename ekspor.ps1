param([string]$Godot = "godot", [string]$FolderKunci = "$HOME/.android/lembah-senja")
$ErrorActionPreference = "Stop"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = "$FolderKunci/rilis.jks"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = "senja"
$rahasia = Get-Content "$FolderKunci/kunci.dpapi" | ConvertTo-SecureString
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = [System.Net.NetworkCredential]::new("", $rahasia).Password
try {
    New-Item -ItemType Directory -Force rilis | Out-Null
    Set-Content rilis/.gdignore ""
    & $Godot --headless --import
    if ($LASTEXITCODE) { throw "Impor gagal" }
    & $Godot --headless --export-release Android rilis/Lembah-Senja.apk
    if ($LASTEXITCODE) { throw "Ekspor gagal" }
} finally {
    Remove-Item Env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
}
