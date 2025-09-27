# ServiceHub - Simple Deploy Script
# Простой деплой проекта на GitHub

Write-Host "ServiceHub Quick Deploy" -ForegroundColor Green
Write-Host "======================" -ForegroundColor Green

# Настройка PowerShell
$ErrorActionPreference = "Continue"
$ProgressPreference = "SilentlyContinue"

# Проверка Git
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "Git not found. Install from https://git-scm.com/" -ForegroundColor Red
    exit 1
}

# Проверка GitHub CLI
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host "GitHub CLI not found. Install from https://cli.github.com/" -ForegroundColor Red
    exit 1
}

Write-Host "All tools found" -ForegroundColor Green

# Настройка репозитория
$repoName = "servicehub-platform"
$repoDescription = "ServiceHub - Service marketplace platform connecting customers with service providers"

Write-Host "Setting up repository '$repoName'..." -ForegroundColor Yellow

# Проверка аутентификации
Write-Host "Checking GitHub authentication..." -ForegroundColor Yellow
$authCheck = gh auth status 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "GitHub login required..." -ForegroundColor Yellow
    gh auth login
}

# Создание репозитория
Write-Host "Creating repository on GitHub..." -ForegroundColor Yellow
$createResult = gh repo create $repoName --public --description $repoDescription --source=. --push 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "Repository created successfully!" -ForegroundColor Green
} else {
    Write-Host "Repository already exists or creation error" -ForegroundColor Yellow
    Write-Host "Continuing with existing repository..." -ForegroundColor Yellow
}

# Настройка удаленного репозитория
Write-Host "Setting up remote repository..." -ForegroundColor Yellow
$repoUrl = "git@github.com:svetalitusa/$repoName.git"

# Проверяем существующие удаленные репозитории
$remotes = git remote -v 2>&1
if ($remotes -match "origin") {
    Write-Host "Updating existing remote repository..." -ForegroundColor Yellow
    git remote set-url origin $repoUrl
} else {
    Write-Host "Adding new remote repository..." -ForegroundColor Yellow
    git remote add origin $repoUrl
}

# Добавление файлов
Write-Host "Adding all files..." -ForegroundColor Yellow
git add .

# Коммит
Write-Host "Creating commit..." -ForegroundColor Yellow
$commitMessage = "feat: Complete ServiceHub platform foundation

Add comprehensive architecture documentation
Add Mermaid diagrams for system design  
Add development rules and guidelines
Add project roadmap and planning
Add deployment scripts and automation
Complete Phase 1.1 (Authentication) ✅
Ready for Phase 1.2 (Request creation) 🚀

All documentation updated to 2025-09-26"

git commit -m $commitMessage

# Пуш в GitHub
Write-Host "Pushing to GitHub..." -ForegroundColor Yellow
git push -u origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host "Project successfully uploaded to GitHub!" -ForegroundColor Green
    Write-Host "URL: https://github.com/svetalitusa/$repoName" -ForegroundColor Cyan
    Write-Host "Status: Ready for Phase 1.2 development" -ForegroundColor Green
} else {
    Write-Host "Error pushing to GitHub" -ForegroundColor Red
    Write-Host "Try running commands manually:" -ForegroundColor Yellow
    Write-Host "  git push -u origin main" -ForegroundColor White
}

Write-Host "Deploy completed!" -ForegroundColor Green
