$ErrorActionPreference = 'Continue'
Set-Location $PSScriptRoot
$log = Join-Path $PSScriptRoot 'yayinla.log'
function L($m){ $t=(Get-Date).ToString('HH:mm:ss'); "$t $m" | Tee-Object -FilePath $log -Append }
"" | Set-Content $log
L "=== Vitrin yayinlama basladi ==="
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
$gh = (Get-Command gh -ErrorAction SilentlyContinue).Source
if(-not $gh){ foreach($p in "$env:ProgramFiles\GitHub CLI\gh.exe","$env:LOCALAPPDATA\Programs\GitHub CLI\gh.exe"){ if(Test-Path $p){$gh=$p} } }
if(-not $gh){ L "gh yok, kuruluyor..."; winget install --id GitHub.cli -e --silent --accept-package-agreements --accept-source-agreements | Out-Null; $gh="$env:ProgramFiles\GitHub CLI\gh.exe" }
L "gh: $gh"
& $gh auth status 2>&1 | Out-Null
if($LASTEXITCODE -ne 0){ L "GitHub girisi gerekiyor: tarayicida acilan sayfadan giris yap."; & $gh auth login --web --git-protocol https }
& $gh auth setup-git 2>&1 | Out-Null
$owner = (& $gh api user --jq .login).Trim()
L "GitHub hesabi: $owner"
try { python olustur.py 2>&1 | % { L $_ } } catch { L "olustur.py calismadi (python yok?), mevcut index.html kullanilacak" }
if(-not (Test-Path '.git')){ git init -b main 2>&1 | % { L $_ } }
if(-not (git config user.email)){ git config user.email "$owner@users.noreply.github.com"; git config user.name "$owner" }
git add -A; git commit -m ("Vitrin guncelleme " + (Get-Date -Format 'yyyy-MM-dd HH:mm')) 2>&1 | Select-Object -Last 2 | % { L $_ }
& $gh repo view "$owner/uyku-vitrin" 2>&1 | Out-Null
if($LASTEXITCODE -ne 0){
  L "Depo olusturuluyor: $owner/uyku-vitrin (public)"
  & $gh repo create uyku-vitrin --public --source . --remote origin --push --description "Sleep Sounds Collection link page" 2>&1 | % { L $_ }
} else {
  if(-not (git remote)){ git remote add origin "https://github.com/$owner/uyku-vitrin.git" }
  git push -u origin main 2>&1 | Select-Object -Last 3 | % { L $_ }
}
& $gh api -X POST "repos/$owner/uyku-vitrin/pages" -f "source[branch]=main" -f "source[path]=/" 2>&1 | Out-Null
$url = "https://$owner.github.io/uyku-vitrin/"
L "SITE ADRESI: $url"
L "(Ilk yayinda sitenin acilmasi 1-2 dakika surebilir.)"
L "=== BITTI ==="
