# AES-256-CBC + HMAC-SHA256 file encryption (Windows PowerShell 5.1 safe, ASCII only)
# Usage: powershell -ExecutionPolicy Bypass -File enc.ps1 -In plain -Out enc -Password pw
param(
  [Parameter(Mandatory=$true)][string]$In,
  [Parameter(Mandatory=$true)][string]$Out,
  [Parameter(Mandatory=$true)][string]$Password
)
$ErrorActionPreference = 'Stop'

$salt = New-Object byte[] 16
$rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
$rng.GetBytes($salt)
$rng.Dispose()

$kdf = New-Object System.Security.Cryptography.Rfc2898DeriveBytes($Password, $salt, 200000, [System.Security.Cryptography.HashAlgorithmName]::SHA256)
$km = $kdf.GetBytes(64)
$encKey = $km[0..31]
$macKey = $km[32..63]

$aes = [System.Security.Cryptography.Aes]::Create()
$aes.KeySize = 256
$aes.Mode = 'CBC'
$aes.Padding = 'PKCS7'
$aes.Key = $encKey
$aes.GenerateIV()
$iv = $aes.IV
$enc = $aes.CreateEncryptor()
$plain = [System.IO.File]::ReadAllBytes((Resolve-Path $In))
$ct = $enc.TransformFinalBlock($plain, 0, $plain.Length)
$enc.Dispose()
$aes.Dispose()

$hmac = New-Object System.Security.Cryptography.HMACSHA256
$hmac.Key = $macKey
$macInput = New-Object byte[] ($salt.Length + $iv.Length + $ct.Length)
[Array]::Copy($salt, 0, $macInput, 0, 16)
[Array]::Copy($iv, 0, $macInput, 16, 16)
[Array]::Copy($ct, 0, $macInput, 32, $ct.Length)
$mac = $hmac.ComputeHash($macInput)
$hmac.Dispose()

$magic = [System.Text.Encoding]::ASCII.GetBytes('SENC1')
$fs = [System.IO.File]::Create($Out)
$fs.Write($magic, 0, 5)
$fs.Write($salt, 0, 16)
$fs.Write($iv, 0, 16)
$fs.Write($mac, 0, 32)
$fs.Write($ct, 0, $ct.Length)
$fs.Dispose()
$sz = (Get-Item $Out).Length
Write-Output ("OK -> {0} ({1} bytes)" -f $Out, $sz)
