# Decrypt counterpart of enc.ps1 (Windows PowerShell 5.1 safe, ASCII only)
# Usage: powershell -ExecutionPolicy Bypass -File dec.ps1 -In enc -Out plain -Password pw
param(
  [Parameter(Mandatory=$true)][string]$In,
  [Parameter(Mandatory=$true)][string]$Out,
  [Parameter(Mandatory=$true)][string]$Password
)
$ErrorActionPreference = 'Stop'

$all = [System.IO.File]::ReadAllBytes((Resolve-Path $In))
$magic = [System.Text.Encoding]::ASCII.GetString($all[0..4])
if ($magic -ne 'SENC1') { throw ("not a SENC1 file: " + $In) }

$salt = $all[5..20]
$iv   = $all[21..36]
$mac  = $all[37..68]
$ct   = $all[69..($all.Length - 1)]

$kdf = New-Object System.Security.Cryptography.Rfc2898DeriveBytes($Password, $salt, 200000, [System.Security.Cryptography.HashAlgorithmName]::SHA256)
$km = $kdf.GetBytes(64)
$encKey = $km[0..31]
$macKey = $km[32..63]

$hmac = New-Object System.Security.Cryptography.HMACSHA256
$hmac.Key = $macKey
$macInput = New-Object byte[] ($salt.Length + $iv.Length + $ct.Length)
[Array]::Copy($salt, 0, $macInput, 0, 16)
[Array]::Copy($iv, 0, $macInput, 16, 16)
[Array]::Copy($ct, 0, $macInput, 32, $ct.Length)
$calc = $hmac.ComputeHash($macInput)
$hmac.Dispose()
$diff = 0
for ($i = 0; $i -lt 32; $i++) { $diff = $diff -bor ($calc[$i] -bxor $mac[$i]) }
if ($diff -ne 0) { throw "wrong password or corrupted file (HMAC mismatch)" }

$aes = [System.Security.Cryptography.Aes]::Create()
$aes.KeySize = 256
$aes.Mode = 'CBC'
$aes.Padding = 'PKCS7'
$aes.Key = $encKey
$aes.IV = $iv
$dec = $aes.CreateDecryptor()
$plain = $dec.TransformFinalBlock($ct, 0, $ct.Length)
$dec.Dispose()
$aes.Dispose()

[System.IO.File]::WriteAllBytes($Out, $plain)
Write-Output ("OK -> {0} ({1} bytes)" -f $Out, $plain.Length)
