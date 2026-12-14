[CmdletBinding()]
param(
  [string]$KeytoolPath = "D:\Java\jdk-17.0.21.1\bin\keytool.exe",
  [string]$ProjectRoot = (Join-Path $PSScriptRoot ".."),
  [string]$Alias = "progress-note"
)

$ErrorActionPreference = "Stop"

$androidDir = Join-Path $ProjectRoot "gsy_github_app_flutter\android"
$keysDir = Join-Path $androidDir "keys"
$keyStorePath = Join-Path $keysDir "progress-note-release.jks"
$keyPropertiesPath = Join-Path $androidDir "key.properties"
$credentialsPath = Join-Path $keysDir "progress-note-release-credentials.txt"

if (-not (Test-Path -LiteralPath $KeytoolPath)) {
  throw "keytool not found: $KeytoolPath"
}
if (Test-Path -LiteralPath $keyStorePath) {
  throw "Release keystore already exists: $keyStorePath"
}
if (Test-Path -LiteralPath $keyPropertiesPath) {
  throw "key.properties already exists: $keyPropertiesPath"
}

New-Item -ItemType Directory -Path $keysDir -Force | Out-Null

$characters = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789"
$password = -join (1..32 | ForEach-Object {
  $characters[[System.Security.Cryptography.RandomNumberGenerator]::GetInt32($characters.Length)]
})

& $KeytoolPath `
  -genkeypair `
  -v `
  -keystore $keyStorePath `
  -storetype JKS `
  -storepass $password `
  -keypass $password `
  -alias $Alias `
  -keyalg RSA `
  -keysize 4096 `
  -validity 10000 `
  -dname "CN=Progress Note, OU=Mobile, O=Lucky Boy, L=Guangzhou, ST=Guangdong, C=CN"

if ($LASTEXITCODE -ne 0) {
  throw "keytool failed with exit code $LASTEXITCODE"
}

@"
storePassword=$password
keyPassword=$password
keyAlias=$Alias
storeFile=keys/progress-note-release.jks
"@ | Set-Content -LiteralPath $keyPropertiesPath -Encoding UTF8

@"
Android production signing credentials

Keystore: $keyStorePath
Alias: $Alias
Store password: $password
Key password: $password
Validity: 10000 days

Back up this file and the JKS. Losing them prevents updates to the installed app.
"@ | Set-Content -LiteralPath $credentialsPath -Encoding UTF8

Write-Output "Created production keystore: $keyStorePath"
Write-Output "Created signing properties: $keyPropertiesPath"
Write-Output "Created credentials backup: $credentialsPath"
