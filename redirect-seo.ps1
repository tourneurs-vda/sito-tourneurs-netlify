
$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$file = Join-Path $root ".htaccess"
$oldUrl = "notizie/concorso-di-tornitura-torni-amo-il-legno-2026-iscriviti"

if (!(Test-Path -LiteralPath $file)) {
    throw "File .htaccess non trovato."
}

$code = [System.IO.File]::ReadAllText($file)

if ($code.Contains($oldUrl)) {
    Write-Host "Redirect gia' presente. Nessuna modifica." -ForegroundColor Yellow
    exit
}

$pattern = '(?m)^RewriteEngine On[ \t]*$'

if ([regex]::Matches($code, $pattern).Count -ne 1) {
    throw "Struttura .htaccess inattesa. Nessuna modifica."
}

$backup = "$file.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
Copy-Item -LiteralPath $file -Destination $backup

$rule = @'
RewriteEngine On

# SEO 18-11-2026 - Recupero vecchio URL concorso
RewriteRule ^notizie/concorso-di-tornitura-torni-amo-il-legno-2026-iscriviti/?$ https://tourneurs.it/concorso [R=301,L,NC]
'@

$newCode = [regex]::Replace($code, $pattern, {
    param($match)
    return $rule
})

$utf8 = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $newCode, $utf8)

Write-Host ""
Write-Host "Redirect 301 inserito correttamente!" -ForegroundColor Green
Write-Host "Backup: $backup"
Write-Host "Modificato soltanto .htaccess"
