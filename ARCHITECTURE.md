# 🏗️ ServiceHub - Полная архитектурная документация

## 📋 Содержание
1. [Обзор системы](#обзор-системы)
2. [Технологический стек](#технологический-стек)
3. [Архитектура приложения](#архитектура-приложения)
4. [База данных](#база-данных)
5. [API Endpoints](#api-endpoints)
6. [Хранение файлов](#хранение-файлов)
7. [Безопасность](#безопасность)
8. [Производительность](#производительность)
9. [Масштабирование](#масштабирование)
10. [Деплой и инфраструктура](#деплой-и-инфраструктура)
11. [Мониторинг](#мониторинг)
12. [Планы развития](#планы-развития)

---

## 🎯 Обзор системы

**ServiceHub** - двусторонняя платформа для поиска услуг, аналог Thumbtack для российского рынка.

### Основные сущности:
- **Заказчики** - ищут исполнителей для своих задач
- **Исполнители** - предлагают услуги и откликаются на заявки
- **Заявки** - описания задач от заказчиков
- **Отклики** - предложения от исполнителей
- **Сообщения** - коммуникация между сторонами

### Ключевые функции:
- Регистрация и аутентификация пользователей
- Создание и управление заявками
- Поиск и фильтрация заявок
- Система откликов и выбора исполнителей
- Внутренняя система сообщений
- Рейтинговая система и отзывы

---

## 🛠 Технологический стек

### Frontend
- **Next.js 14** - React фреймворк с App Router
- **TypeScript** - Строгая типизация
- **Tailwind CSS** - Utility-first CSS фреймворк
- **Framer Motion** - Библиотека анимаций
- **Lucide React** - Иконки
- **React Hook Form** - Управление формами
- **Zod** - Валидация схем

### Backend
- **Next.js API Routes** - Серверные API endpoints
- **Prisma** - ORM для работы с базой данных
- **PostgreSQL** - Основная база данных
- **Redis** - Кеширование и сессии
- **JWT** - Аутентификация
- **bcryptjs** - Хеширование паролей

### Хранение файлов
- **Cloudinary** - Облачное хранение и обработка медиа
- **AWS S3** - Альтернативное хранилище (для масштабирования)

### Инфраструктура
- **Vercel** - Хостинг и деплой
- **Neon/Supabase** - Управляемая PostgreSQL
- **Cloudflare** - CDN и защита

---

## 🏗 Архитектура приложения

### Структура проекта
```
src/
├── app/                          # Next.js App Router
│   ├── api/                     # API endpoints
│   │   ├── auth/                # Аутентификация
│   │   ├── requests/            # Заявки
│   │   ├── responses/           # Отклики
│   │   ├── messages/            # Сообщения
│   │   └── upload/              # Загрузка файлов
│   ├── auth/                    # Страницы аутентификации
│   ├── dashboard/               # Дашборды пользователей
│   ├── requests/                # Управление заявками
│   ├── profile/                 # Профили пользователей
│   └── messages/                # Система сообщений
├── components/                   # React компоненты
│   ├── auth/                    # Формы аутентификации
│   ├── requests/                # Компоненты заявок
│   ├── ui/                      # Базовые UI компоненты
│   └── forms/                   # Переиспользуемые формы
├── lib/                         # Утилиты и конфигурация
│   ├── auth.ts                  # Логика аутентификации
│   ├── db.ts                    # Подключение к БД
│   ├── types.ts                 # TypeScript типы
│   ├── validations.ts           # Схемы валидации
│   └── utils.ts                 # Вспомогательные функции
└── hooks/                       # Custom React hooks
    ├── useAuth.ts               # Хук аутентификации
    ├── useRequests.ts           # Хук для заявок
    └── useMessages.ts           # Хук для сообщений
```

### Архитектурные слои
```mermaid
graph TB
    A[Presentation Layer] --> B[API Layer]
    B --> C[Business Logic Layer]
    C --> D[Data Access Layer]
    D --> E[Database Layer]
    
    F[File Storage] --> B
    G[Cache Layer] --> C
    H[External Services] --> C
```

---

## 🗄 База данных

### Схема базы данных
```sql
-- Пользователи
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  name VARCHAR(255) NOT NULL,
  user_type VARCHAR(20) NOT NULL CHECK (user_type IN ('customer', 'provider')),
  phone VARCHAR(20),
  avatar_url TEXT,
  is_verified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Профили заказчиков
CREATE TABLE customer_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  location VARCHAR(255),
  preferred_categories TEXT[],
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Профили исполнителей
CREATE TABLE provider_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  bio TEXT,
  skills TEXT[],
  location VARCHAR(255) NOT NULL,
  rating DECIMAL(3,2) DEFAULT 0.0,
  completed_jobs INTEGER DEFAULT 0,
  price_range_min INTEGER,
  price_range_max INTEGER,
  is_verified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Категории услуг
CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL,
  slug VARCHAR(255) UNIQUE NOT NULL,
  description TEXT,
  icon VARCHAR(100),
  parent_id UUID REFERENCES categories(id),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Заявки
CREATE TABLE requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id UUID REFERENCES users(id) ON DELETE CASCADE,
  category_id UUID REFERENCES categories(id),
  title VARCHAR(255) NOT NULL,
  description TEXT NOT NULL,
  budget_min INTEGER,
  budget_max INTEGER,
  location VARCHAR(255),
  status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'in_progress', 'completed', 'cancelled')),
  urgent BOOLEAN DEFAULT FALSE,
  deadline DATE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Отклики
CREATE TABLE responses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id UUID REFERENCES requests(id) ON DELETE CASCADE,
  provider_id UUID REFERENCES users(id) ON DELETE CASCADE,
  message TEXT NOT NULL,
  proposed_price INTEGER,
  status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected')),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Сообщения
CREATE TABLE messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id UUID REFERENCES requests(id) ON DELETE CASCADE,
  sender_id UUID REFERENCES users(id) ON DELETE CASCADE,
  receiver_id UUID REFERENCES users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Файлы
CREATE TABLE files (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  request_id UUID REFERENCES requests(id) ON DELETE CASCADE,
  file_type VARCHAR(20) NOT NULL CHECK (file_type IN ('profile', 'portfolio', 'request', 'document')),
  file_url TEXT NOT NULL,
  file_name VARCHAR(255) NOT NULL,
  file_size INTEGER NOT NULL,
  mime_type VARCHAR(100) NOT NULL,
  cloudinary_public_id VARCHAR(255),
  created_at TIMESTAMP DEFAULT NOW()
);

-- Отзывы
CREATE TABLE reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  request_id UUID REFERENCES requests(id) ON DELETE CASCADE,
  reviewer_id UUID REFERENCES users(id) ON DELETE CASCADE,
  reviewee_id UUID REFERENCES users(id) ON DELETE CASCADE,
  rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Индексы для производительности
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_user_type ON users(user_type);
CREATE INDEX idx_requests_customer_id ON requests(customer_id);
CREATE INDEX idx_requests_category_id ON requests(category_id);
CREATE INDEX idx_requests_status ON requests(status);
CREATE INDEX idx_requests_location ON requests(location);
CREATE INDEX idx_responses_request_id ON responses(request_id);
CREATE INDEX idx_responses_provider_id ON responses(provider_id);
CREATE INDEX idx_messages_request_id ON messages(request_id);
CREATE INDEX idx_files_user_id ON files(user_id);
CREATE INDEX idx_files_request_id ON files(request_id);
```

---

## 🔌 API Endpoints

### Аутентификация
```
POST /api/auth/register     # Регистрация пользователя
POST /api/auth/login        # Вход в систему
POST /api/auth/logout       # Выход из системы
GET  /api/auth/me           # Текущий пользователь
POST /api/auth/refresh      # Обновление токена
```

### Заявки
```
GET    /api/requests                    # Список заявок
POST   /api/requests                    # Создание заявки
GET    /api/requests/[id]               # Детали заявки
PUT    /api/requests/[id]               # Обновление заявки
DELETE /api/requests/[id]               # Удаление заявки
GET    /api/requests/search             # Поиск заявок
```

### Отклики
```
GET    /api/responses                   # Список откликов
POST   /api/responses                   # Создание отклика
GET    /api/responses/[id]              # Детали отклика
PUT    /api/responses/[id]              # Обновление отклика
DELETE /api/responses/[id]              # Удаление отклика
```

### Сообщения
```
GET    /api/messages                    # Список сообщений
POST   /api/messages                    # Отправка сообщения
GET    /api/messages/[id]               # Детали сообщения
PUT    /api/messages/[id]/read          # Отметка как прочитанное
```

### Файлы
```
POST   /api/upload                      # Загрузка файла
DELETE /api/upload/[id]                 # Удаление файла
GET    /api/files/[id]                  # Получение файла
```

### Профили
```
GET    /api/profile                     # Профиль пользователя
PUT    /api/profile                     # Обновление профиля
POST   /api/profile/avatar              # Загрузка аватара
```

---

## 📁 Хранение файлов

### Архитектура хранения
```mermaid
graph TB
    A[Пользователь] --> B[Next.js App]
    B --> C[Upload API]
    C --> D[Cloudinary]
    D --> E[CDN]
    E --> F[Пользователь]
    
    G[Image Processing] --> D
    H[Video Processing] --> D
    I[Thumbnails] --> D
```

### Типы файлов
- **Профили**: Аватары пользователей (до 5MB)
- **Портфолио**: Фото работ исполнителей (до 10MB)
- **Заявки**: Фото задач заказчиков (до 20MB)
- **Документы**: Сертификаты, лицензии (до 50MB)

### Обработка файлов
- **Автоматическое сжатие** изображений
- **Генерация превью** для видео
- **Водяные знаки** для защиты контента
- **CDN доставка** для быстрой загрузки

---

## 🔒 Безопасность

### Аутентификация и авторизация
- **JWT токены** с 7-дневным сроком действия
- **HTTP-only cookies** для предотвращения XSS
- **bcrypt** с 12 раундами для хеширования паролей
- **Rate limiting** для защиты от брутфорса

### Валидация данных
- **Zod схемы** для валидации API
- **React Hook Form** для клиентской валидации
- **Sanitization** пользовательского ввода
- **CSRF токены** для защиты форм

### Защита файлов
- **Проверка MIME типов** загружаемых файлов
- **Ограничение размера** файлов
- **Сканирование на вирусы** (в будущем)
- **Права доступа** к файлам

---

## ⚡ Производительность

### Оптимизации Next.js
- **Static Generation** для статических страниц
- **Server-Side Rendering** для динамического контента
- **Code Splitting** автоматически
- **Image Optimization** встроенная

### Кеширование
- **Redis** для кеширования API ответов
- **CDN** для статических ресурсов
- **Browser caching** для повторных запросов
- **Database query caching** через Prisma

### Мониторинг производительности
- **Core Web Vitals** отслеживание
- **Bundle size** анализ
- **API response times** мониторинг
- **Database query performance** профилирование

---

## 📈 Масштабирование

### Горизонтальное масштабирование
```mermaid
graph TB
    A[Load Balancer] --> B[App Instance 1]
    A --> C[App Instance 2]
    A --> D[App Instance N]
    
    B --> E[Database Cluster]
    C --> E
    D --> E
    
    F[Redis Cluster] --> B
    F --> C
    F --> D
```

### План масштабирования по этапам

#### Этап 1: MVP (0-1K пользователей)
- **Vercel** + **Neon PostgreSQL**
- **Cloudinary** для файлов
- **Redis** для кеширования
- **Стоимость**: ~$60/мес

#### Этап 2: Рост (1K-10K пользователей)
- **Vercel Pro** + **Neon Scale**
- **Elasticsearch** для поиска
- **Message queues** для фоновых задач
- **Стоимость**: ~$200/мес

#### Этап 3: Масштаб (10K-100K пользователей)
- **Kubernetes** + **AWS/GCP**
- **Микросервисная архитектура**
- **Собственная CDN**
- **Стоимость**: ~$1000/мес

#### Этап 4: Enterprise (100K+ пользователей)
- **Собственная инфраструктура**
- **Глобальное масштабирование**
- **Dedicated серверы**
- **Стоимость**: $5000+/мес

---

## 🚀 Деплой и инфраструктура

### CI/CD Pipeline
```mermaid
graph LR
    A[GitHub] --> B[Vercel]
    B --> C[Staging]
    C --> D[Production]
    
    E[Tests] --> B
    F[Build] --> B
    G[Deploy] --> C
```

### Переменные окружения
```bash
# База данных
DATABASE_URL="postgresql://user:pass@host:5432/servicehub"

# Аутентификация
JWT_SECRET="your-secret-key"
NEXTAUTH_SECRET="your-nextauth-secret"

# Файлы
CLOUDINARY_CLOUD_NAME="your-cloud-name"
CLOUDINARY_API_KEY="your-api-key"
CLOUDINARY_API_SECRET="your-api-secret"

# Кеширование
REDIS_URL="redis://localhost:6379"

# Внешние сервисы
SENDGRID_API_KEY="your-sendgrid-key"
STRIPE_SECRET_KEY="your-stripe-key"
```

### Мониторинг и логирование
- **Sentry** для отслеживания ошибок
- **Vercel Analytics** для метрик
- **Winston** для структурированного логирования
- **DataDog** для мониторинга инфраструктуры

---

## 📊 Мониторинг

### Ключевые метрики
- **Пользователи**: Регистрации, активность, retention
- **Заявки**: Создание, просмотры, конверсия
- **Отклики**: Количество, время отклика, принятие
- **Производительность**: Время ответа, ошибки, доступность

### Дашборды
- **Admin Dashboard** для управления платформой
- **Analytics Dashboard** для бизнес-метрик
- **Technical Dashboard** для мониторинга системы

---

## 🎯 Планы развития

### Фаза 1: MVP (4-6 недель)
- ✅ Аутентификация и профили
- 🔄 Создание и просмотр заявок
- 🔄 Базовая система откликов
- 🔄 Внутренние сообщения

### Фаза 2: Расширенный функционал (6-8 недель)
- 📋 Рейтинговая система
- 📋 Геолокация и поиск
- 📋 Улучшенные профили
- 📋 Платежная система

### Фаза 3: Масштабирование (8-12 недель)
- 📋 Мобильное приложение
- 📋 API для партнеров
- 📋 Аналитика и отчеты
- 📋 Многоязычность

---

## 📚 Дополнительные ресурсы

### Документация
- [Next.js Documentation](https://nextjs.org/docs)
- [Prisma Documentation](https://www.prisma.io/docs)
- [Tailwind CSS](https://tailwindcss.com/docs)
- [Cloudinary Documentation](https://cloudinary.com/documentation)

### Полезные ссылки
- [Vercel Dashboard](https://vercel.com/dashboard)
- [Neon Console](https://console.neon.tech)
- [Cloudinary Console](https://cloudinary.com/console)

---

*Последнее обновление: 2025-09-26*
*Версия документации: 1.1*
