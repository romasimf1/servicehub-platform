# ServiceHub - Git Commands Helper
# Утилиты для работы с Git без зависаний

# Настройка PowerShell для работы с Git
$ErrorActionPreference = "Continue"
$ProgressPreference = "SilentlyContinue"

# Функция для безопасного выполнения команд
function Invoke-GitCommand {
    param(
        [string]$Command,
        [int]$TimeoutSeconds = 30
    )
    
    Write-Host "🔄 Выполняем: git $Command" -ForegroundColor Yellow
    
    try {
        $result = & git $Command.Split(' ') 2>&1
        $exitCode = $LASTEXITCODE
        
        if ($exitCode -eq 0) {
            Write-Host "✅ Команда выполнена успешно" -ForegroundColor Green
            return $result
        } else {
            Write-Host "❌ Ошибка выполнения команды (код: $exitCode)" -ForegroundColor Red
            Write-Host $result -ForegroundColor Red
            return $null
        }
    } catch {
        Write-Host "❌ Исключение при выполнении команды: $_" -ForegroundColor Red
        return $null
    }
}

# Функция для быстрого коммита
function New-QuickCommit {
    param(
        [string]$Message,
        [string[]]$Files = @(".")
    )
    
    Write-Host "📁 Добавляем файлы: $($Files -join ', ')" -ForegroundColor Yellow
    Invoke-GitCommand "add $($Files -join ' ')"
    
    Write-Host "💾 Создаем коммит: $Message" -ForegroundColor Yellow
    Invoke-GitCommand "commit -m `"$Message`""
}

# Функция для быстрого пуша
function Push-ToGitHub {
    param(
        [string]$Branch = "main"
    )
    
    Write-Host "🚀 Отправляем в GitHub (ветка: $Branch)" -ForegroundColor Yellow
    Invoke-GitCommand "push -u origin $Branch"
}

# Функция для проверки статуса
function Get-GitStatus {
    Write-Host "📊 Статус репозитория:" -ForegroundColor Cyan
    Invoke-GitCommand "status"
}

# Функция для настройки репозитория
function Set-GitRepository {
    param(
        [string]$RepoUrl
    )
    
    Write-Host "🔗 Настраиваем удаленный репозиторий: $RepoUrl" -ForegroundColor Yellow
    
    # Проверяем существующие удаленные репозитории
    $remotes = Invoke-GitCommand "remote -v"
    if ($remotes -match "origin") {
        Write-Host "⚠️ Удаленный репозиторий 'origin' уже существует, обновляем..." -ForegroundColor Yellow
        Invoke-GitCommand "remote set-url origin $RepoUrl"
    } else {
        Write-Host "➕ Добавляем новый удаленный репозиторий..." -ForegroundColor Yellow
        Invoke-GitCommand "remote add origin $RepoUrl"
    }
}

# Экспорт функций для использования
Export-ModuleMember -Function @(
    'Invoke-GitCommand',
    'New-QuickCommit', 
    'Push-ToGitHub',
    'Get-GitStatus',
    'Set-GitRepository'
)

Write-Host "✅ Git Commands Helper загружен" -ForegroundColor Green
Write-Host "Доступные команды:" -ForegroundColor Cyan
Write-Host "  New-QuickCommit -Message 'текст' -Files @('file1', 'file2')" -ForegroundColor White
Write-Host "  Push-ToGitHub -Branch 'main'" -ForegroundColor White
Write-Host "  Get-GitStatus" -ForegroundColor White
Write-Host "  Set-GitRepository -RepoUrl 'git@github.com:user/repo.git'" -ForegroundColor White
