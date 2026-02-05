$ErrorActionPreference = "Stop"
$path = "c:\Users\ilikh\Downloads\ofpnmcalabcbjgholdjcjblkibolbppb[1]"

Write-Host "Navigating to: $path"
Set-Location -LiteralPath $path

Write-Host "Initializing Git..."
git init

Write-Host "Adding files..."
git add .

Write-Host "Committing..."
try {
    git commit -m "Rebrand to Nano AI"
} catch {
    Write-Host "Commit failed (maybe nothing to commit?), proceeding..."
}

Write-Host "Renaming branch..."
git branch -M main

Write-Host "Setting remote..."
try {
    git remote remove origin
} catch {}
git remote add origin https://github.com/Likhith2007/Nano-AI.git

Write-Host "Pushing..."
git push -u origin main
