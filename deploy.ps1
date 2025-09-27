# ServiceHub - Quick Deploy Script
# Быстрый деплой проекта на GitHub

Write-Host "🚀 ServiceHub Quick Deploy" -ForegroundColor Green
Write-Host "=========================" -ForegroundColor Green

# Настройка PowerShell
$ErrorActionPreference = "Continue"
$ProgressPreference = "SilentlyContinue"

# Проверка Git
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "❌ Git не найден. Установите Git с https://git-scm.com/" -ForegroundColor Red
    exit 1
}

# Проверка GitHub CLI
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host "❌ GitHub CLI не найден. Установите с https://cli.github.com/" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Все необходимые инструменты найдены" -ForegroundColor Green

# Настройка репозитория
$repoName = "servicehub-platform"
$repoDescription = "ServiceHub - Service marketplace platform connecting customers with service providers"

Write-Host "📦 Настраиваем репозиторий '$repoName'..." -ForegroundColor Yellow

# Проверка аутентификации
Write-Host "🔐 Проверяем аутентификацию GitHub..." -ForegroundColor Yellow
$authCheck = gh auth status 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "🔑 Требуется вход в GitHub..." -ForegroundColor Yellow
    gh auth login
}

# Создание репозитория
Write-Host "📁 Создаем репозиторий на GitHub..." -ForegroundColor Yellow
$createResult = gh repo create $repoName --public --description $repoDescription --source=. --push 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Репозиторий создан успешно!" -ForegroundColor Green
} else {
    Write-Host "⚠️ Репозиторий уже существует или ошибка создания" -ForegroundColor Yellow
    Write-Host "Продолжаем с существующим репозиторием..." -ForegroundColor Yellow
}

# Настройка удаленного репозитория
Write-Host "🔗 Настраиваем удаленный репозиторий..." -ForegroundColor Yellow
$repoUrl = "git@github.com:svetalitusa/$repoName.git"

# Проверяем существующие удаленные репозитории
$remotes = git remote -v 2>&1
if ($remotes -match "origin") {
    Write-Host "🔄 Обновляем существующий удаленный репозиторий..." -ForegroundColor Yellow
    git remote set-url origin $repoUrl
} else {
    Write-Host "➕ Добавляем новый удаленный репозиторий..." -ForegroundColor Yellow
    git remote add origin $repoUrl
}

# Добавление файлов
Write-Host "📁 Добавляем все файлы..." -ForegroundColor Yellow
git add .

# Коммит
Write-Host "💾 Создаем коммит..." -ForegroundColor Yellow
$commitMessage = @"
feat: Complete ServiceHub platform foundation

Add comprehensive architecture documentation
Add Mermaid diagrams for system design  
Add development rules and guidelines
Add project roadmap and planning
Add deployment scripts and automation
Complete Phase 1.1 (Authentication) ✅
Ready for Phase 1.2 (Request creation) 🚀

All documentation updated to 2025-09-26
"@

git commit -m $commitMessage

# Пуш в GitHub
Write-Host "🚀 Отправляем в GitHub..." -ForegroundColor Yellow
git push -u origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host "🎉 Проект успешно загружен в GitHub!" -ForegroundColor Green
    Write-Host "🔗 URL: https://github.com/svetalitusa/$repoName" -ForegroundColor Cyan
    Write-Host "📊 Статус: Готов к разработке Фазы 1.2" -ForegroundColor Green
} else {
    Write-Host "❌ Ошибка при отправке в GitHub" -ForegroundColor Red
    Write-Host "Попробуйте выполнить команды вручную:" -ForegroundColor Yellow
    Write-Host "  git push -u origin main" -ForegroundColor White
}

Write-Host "✅ Деплой завершен!" -ForegroundColor Green
