# ServiceHub - GitHub Setup Script
# Автоматическая настройка GitHub репозитория

param(
    [string]$RepoName = "servicehub-platform",
    [string]$Description = "ServiceHub - Service marketplace platform connecting customers with service providers",
    [switch]$Public = $true,
    [switch]$SkipAuth = $false
)

Write-Host "🚀 ServiceHub GitHub Setup Script" -ForegroundColor Green
Write-Host "=================================" -ForegroundColor Green

# Проверка наличия GitHub CLI
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host "❌ GitHub CLI не найден. Установите его с https://cli.github.com/" -ForegroundColor Red
    exit 1
}

Write-Host "✅ GitHub CLI найден" -ForegroundColor Green

# Аутентификация (если не пропущена)
if (-not $SkipAuth) {
    Write-Host "🔐 Проверка аутентификации..." -ForegroundColor Yellow
    $authStatus = gh auth status 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "🔑 Требуется аутентификация в GitHub..." -ForegroundColor Yellow
        gh auth login
    } else {
        Write-Host "✅ Уже аутентифицирован в GitHub" -ForegroundColor Green
    }
}

# Создание репозитория
Write-Host "📦 Создание репозитория '$RepoName'..." -ForegroundColor Yellow

$visibility = if ($Public) { "public" } else { "private" }
$createCommand = "gh repo create $RepoName --$visibility --description `"$Description`" --source=. --push"

try {
    Invoke-Expression $createCommand
    Write-Host "✅ Репозиторий '$RepoName' создан успешно!" -ForegroundColor Green
} catch {
    Write-Host "❌ Ошибка при создании репозитория: $_" -ForegroundColor Red
    exit 1
}

# Настройка удаленного репозитория
Write-Host "🔗 Настройка удаленного репозитория..." -ForegroundColor Yellow

# Получаем URL репозитория
$repoUrl = gh repo view $RepoName --json url --jq '.url'
$sshUrl = $repoUrl -replace 'https://github.com/', 'git@github.com:'

# Устанавливаем удаленный репозиторий
git remote add origin $sshUrl
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Удаленный репозиторий настроен" -ForegroundColor Green
} else {
    Write-Host "⚠️ Удаленный репозиторий уже существует, обновляем URL..." -ForegroundColor Yellow
    git remote set-url origin $sshUrl
}

# Добавление всех файлов
Write-Host "📁 Добавление файлов в git..." -ForegroundColor Yellow
git add .

# Коммит
Write-Host "💾 Создание коммита..." -ForegroundColor Yellow
$commitMessage = @"
feat: Initial commit with complete architecture

- Add comprehensive architecture documentation
- Add Mermaid diagrams for system design
- Add development rules and guidelines
- Add project roadmap and planning
- Complete ServiceHub platform foundation

Ready for Phase 1.2 development (Request creation)
"@

git commit -m $commitMessage

# Пуш в репозиторий
Write-Host "🚀 Отправка в GitHub..." -ForegroundColor Yellow
git push -u origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host "🎉 Проект успешно загружен в GitHub!" -ForegroundColor Green
    Write-Host "🔗 URL: https://github.com/$(gh api user --jq '.login')/$RepoName" -ForegroundColor Cyan
} else {
    Write-Host "❌ Ошибка при отправке в GitHub" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Настройка GitHub завершена успешно!" -ForegroundColor Green
