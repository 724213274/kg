[CmdletBinding()]
param(
  [ValidateSet("dev", "test", "prod")]
  [string]$Profile = "dev",
  [string]$EnvFile = (Join-Path $PSScriptRoot "..\config\renren.env"),
  [string]$JarPath = (Join-Path $PSScriptRoot "..\renren-admin\target\renren-admin.jar"),
  [switch]$ValidateOnly
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $EnvFile)) {
  throw "COS environment file not found: $EnvFile. Create it from config/renren.env.example."
}

if (-not (Test-Path -LiteralPath $JarPath)) {
  throw "Backend JAR not found: $JarPath. Build it with Maven first."
}

Get-Content -LiteralPath $EnvFile -Encoding UTF8 | ForEach-Object {
  $line = $_.Trim()
  if ($line.Length -eq 0 -or $line.StartsWith("#")) {
    return
  }

  $separatorIndex = $line.IndexOf("=")
  if ($separatorIndex -le 0) {
    return
  }

  $name = $line.Substring(0, $separatorIndex).Trim()
  $value = $line.Substring($separatorIndex + 1).Trim()
  if ($value.Length -eq 0 -or $value -eq "新SecretId" -or $value -eq "新SecretKey") {
    throw "${name} still contains a placeholder value"
  }
  Set-Item -Path "Env:$name" -Value $value
}

if ($env:RENREN_QCLOUD_SECRET_ID -notmatch "^AKID\S+$") {
  throw "RENREN_QCLOUD_SECRET_ID has an invalid format"
}
if ($env:RENREN_QCLOUD_SECRET_KEY.Length -lt 20) {
  throw "RENREN_QCLOUD_SECRET_KEY has an invalid length"
}
if ($ValidateOnly) {
  Write-Output "COS environment validation passed for profile: $Profile"
  return
}

$javaHome = $env:JAVA_HOME
if ([string]::IsNullOrWhiteSpace($javaHome)) {
  throw "JAVA_HOME is not set. Example: `$env:JAVA_HOME='D:\Java\jdk-17.0.21.1'"
}

$javaExe = Join-Path $javaHome "bin\java.exe"
if (-not (Test-Path -LiteralPath $javaExe)) {
  throw "java.exe was not found under JAVA_HOME: $javaExe"
}

& $javaExe -jar $JarPath "--spring.profiles.active=$Profile"
exit $LASTEXITCODE
