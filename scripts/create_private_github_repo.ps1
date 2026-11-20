# Creates a new PRIVATE GitHub repository under the connected euno-dev account.
# Requires Git for Windows and GitHub CLI (gh) authenticated as euno-dev.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
Push-Location $root
try {
  git --version
  if ($LASTEXITCODE -ne 0) { throw 'Install Git for Windows.' }
  gh --version
  if ($LASTEXITCODE -ne 0) { throw 'Install GitHub CLI and run gh auth login.' }
  $login = (gh api user --jq '.login').Trim()
  if ($LASTEXITCODE -ne 0 -or $login -ne 'euno-dev') {
    throw "GitHub CLI must be authenticated as euno-dev, not $login."
  }
  $prevEap = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  gh repo view 'euno-dev/query-kabayan' --json name 2>$null | Out-Null
  $ErrorActionPreference = $prevEap
  if ($LASTEXITCODE -eq 0) {
    throw 'The repository euno-dev/query-kabayan already exists. Do not overwrite it; see docs/offline/GITHUB_REPOSITORY_AND_RELEASE.md.'
  }
  if (!(Test-Path '.git')) { git init }
  git add .
  if ($LASTEXITCODE -ne 0) { throw 'git add failed.' }
  git commit -m 'Standalone offline Query Kabayan Flutter SQLite edition'
  if ($LASTEXITCODE -ne 0) { throw 'Commit failed. Configure Git user.name and user.email first.' }
  git branch -M main
  if ($LASTEXITCODE -ne 0) { throw 'Could not select main branch.' }
  gh repo create 'euno-dev/query-kabayan' --private --source=. --remote=origin --push
  if ($LASTEXITCODE -ne 0) { throw 'GitHub repository upload failed. Review CLI output.' }
  Write-Host 'Created and pushed https://github.com/euno-dev/query-kabayan'
  Write-Host 'Next: Actions > Offline Android and Windows builds; inspect tests and artifacts.'
} finally {
  Pop-Location
}
