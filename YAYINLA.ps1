$ErrorActionPreference = 'Continue'
Set-Location $PSScriptRoot
$log = Join-Path $PSScriptRoot 'yayinla.log'
function L($m){ $t=(Get-Date).ToString('HH:mm:ss'); "$t $m" | Tee-Object -FilePath $log -Append }
"" | Set-Content $log
L "=== Vitrin yayinlama basladi ==="
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
$gh = (Get-Command gh -ErrorAction SilentlyContinue).Source
foreach($p in "$env:ProgramFiles\GitHub CLI\gh.exe","$env:LOCALAPPDATA\Programs\GitHub CLI\gh.exe","C:\Users\PC\Developer\ai-builders\gh\bin\gh.exe"){ if(-not $gh -and (Test-Path $p)){$gh=$p} }
if(-not $gh){
  L "gh bulunamadi, GitHub'dan indiriliyor (tasinabilir surum)..."
  $rel = Invoke-RestMethod -Uri 'https://api.github.com/repos/cli/cli/releases/latest' -Headers @{ 'User-Agent'='install' }
  $a = $rel.assets | ? { $_.name -match 'windows_amd64\.zip$' } | Select-Object -First 1
  $zip = Join-Path $env:TEMP $a.name
  Invoke-WebRequest -Uri $a.browser_download_url -OutFile $zip -UseBasicParsing
  $dst = 'C:\Users\PC\Developer\ai-builders\gh'
  Expand-Archive -Path $zip -DestinationPath $dst -Force
  $gh = (Get-ChildItem $dst -Recurse -Filter gh.exe | Select-Object -First 1).FullName
}
if(-not $gh -or -not (Test-Path $gh)){ L "HATA: gh kurulamadi. Durduruldu."; exit 1 }
L "gh: $gh"
& $gh auth status 2>&1 | Out-Null
if($LASTEXITCODE -ne 0){ L "GitHub girisi gerekiyor: tarayicida acilan sayfadan giris yap."; & $gh auth login --hostname github.com --web --git-protocol https }
& $gh auth setup-git 2>&1 | Out-Null
$owner = "$(& $gh api user --jq .login 2>$null)".Trim()
L "GitHub hesabi: $owner"
if(-not $owner){ L "HATA: GitHub girisi yapilmadi. YAYINLA.bat dosyasini tekrar calistirip tarayicidan giris yap."; exit 1 }
try { python olustur.py 2>&1 | % { L $_ } } catch { L "olustur.py calismadi (python yok?), mevcut index.html kullanilacak" }
if(-not (Test-Path '.gitignore')){ "yayinla.log`n" | Set-Content .gitignore }; git rm --cached yayinla.log 2>$null | Out-Null
if(-not (Test-Path '.git')){ git init -b main 2>&1 | % { L $_ } }
if(-not (git config user.email)){ git config user.email "$owner@users.noreply.github.com"; git config user.name "$owner" }
git add -A; git commit -m ("Vitrin guncelleme " + (Get-Date -Format 'yyyy-MM-dd HH:mm')) 2>&1 | Select-Object -Last 2 | % { L $_ }
& $gh repo view "$owner/uyku-vitrin" 2>&1 | Out-Null
if($LASTEXITCODE -ne 0){
  L "Depo olusturuluyor: $owner/uyku-vitrin (public)"
  git remote remove origin 2>$null; & $gh repo create uyku-vitrin --public --source . --remote origin --push --description "Sleep Sounds Collection link page" 2>&1 | % { L $_ }
} else {
  if(git remote){ git remote set-url origin "https://github.com/$owner/uyku-vitrin.git" } else { git remote add origin "https://github.com/$owner/uyku-vitrin.git" }
  git push -u origin main 2>&1 | Select-Object -Last 3 | % { L $_ }
}
& $gh api -X POST "repos/$owner/uyku-vitrin/pages" -f "source[branch]=main" -f "source[path]=/" 2>&1 | Out-Null
$url = "https://$owner.github.io/uyku-vitrin/"
L "SITE ADRESI: $url"
L "(Ilk yayinda sitenin acilmasi 1-2 dakika surebilir.)"
L "=== BITTI ==="
