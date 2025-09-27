# 🏗️ ServiceHub - Диаграммы архитектуры

## 📊 Общая архитектура системы

```mermaid
graph TB
    A[Пользователи] --> B[CloudFlare CDN]
    B --> C[Vercel Edge]
    C --> D[Next.js App]
    
    D --> E[API Routes]
    E --> F[Business Logic]
    F --> G[Database Layer]
    
    G --> H[PostgreSQL]
    G --> I[Redis Cache]
    
    E --> J[File Storage]
    J --> K[Cloudinary]
    K --> L[CDN]
    
    M[Background Jobs] --> N[Message Queue]
    N --> O[Email Service]
    N --> P[Search Indexing]
    N --> Q[Notifications]
    
    R[Monitoring] --> S[Sentry]
    R --> T[Analytics]
    R --> U[Logs]
```

## 🗄️ Архитектура базы данных

```mermaid
erDiagram
    USERS ||--o{ CUSTOMER_PROFILES : has
    USERS ||--o{ PROVIDER_PROFILES : has
    USERS ||--o{ REQUESTS : creates
    USERS ||--o{ RESPONSES : creates
    USERS ||--o{ MESSAGES : sends
    USERS ||--o{ FILES : uploads
    USERS ||--o{ REVIEWS : writes
    
    REQUESTS ||--o{ RESPONSES : has
    REQUESTS ||--o{ MESSAGES : contains
    REQUESTS ||--o{ FILES : contains
    REQUESTS ||--o{ REVIEWS : generates
    
    CATEGORIES ||--o{ REQUESTS : categorizes
    
    USERS {
        uuid id PK
        string email UK
        string password_hash
        string name
        enum user_type
        string phone
        string avatar_url
        boolean is_verified
        timestamp created_at
        timestamp updated_at
    }
    
    REQUESTS {
        uuid id PK
        uuid customer_id FK
        uuid category_id FK
        string title
        text description
        integer budget_min
        integer budget_max
        string location
        enum status
        boolean urgent
        date deadline
        timestamp created_at
        timestamp updated_at
    }
    
    RESPONSES {
        uuid id PK
        uuid request_id FK
        uuid provider_id FK
        text message
        integer proposed_price
        enum status
        timestamp created_at
        timestamp updated_at
    }
```

## 🔄 Поток данных заявки

```mermaid
sequenceDiagram
    participant C as Заказчик
    participant A as App
    participant API as API
    participant DB as Database
    participant P as Исполнитель
    
    C->>A: Создает заявку
    A->>API: POST /api/requests
    API->>DB: Сохраняет заявку
    DB-->>API: Подтверждение
    API-->>A: Успех
    A-->>C: Заявка создана
    
    P->>A: Просматривает заявки
    A->>API: GET /api/requests
    API->>DB: Запрос заявок
    DB-->>API: Список заявок
    API-->>A: Данные заявок
    A-->>P: Отображение заявок
    
    P->>A: Откликается на заявку
    A->>API: POST /api/responses
    API->>DB: Сохраняет отклик
    DB-->>API: Подтверждение
    API-->>A: Успех
    A-->>P: Отклик отправлен
    
    C->>A: Просматривает отклики
    A->>API: GET /api/responses
    API->>DB: Запрос откликов
    DB-->>API: Список откликов
    API-->>A: Данные откликов
    A-->>C: Отображение откликов
```

## 🚀 План масштабирования

```mermaid
graph TB
    subgraph "Этап 1: MVP (0-1K пользователей)"
        A1[Vercel] --> B1[Neon PostgreSQL]
        A1 --> C1[Cloudinary]
        A1 --> D1[Redis]
    end
    
    subgraph "Этап 2: Рост (1K-10K пользователей)"
        A2[Vercel Pro] --> B2[Neon Scale]
        A2 --> C2[Cloudinary Pro]
        A2 --> D2[Redis Cluster]
        A2 --> E2[Elasticsearch]
    end
    
    subgraph "Этап 3: Масштаб (10K-100K пользователей)"
        A3[Kubernetes] --> B3[PostgreSQL Cluster]
        A3 --> C3[AWS S3]
        A3 --> D3[Redis Cluster]
        A3 --> E3[Elasticsearch Cluster]
        A3 --> F3[Message Queues]
    end
    
    subgraph "Этап 4: Enterprise (100K+ пользователей)"
        A4[Multi-Region] --> B4[Database Sharding]
        A4 --> C4[Global CDN]
        A4 --> D4[Distributed Cache]
        A4 --> E4[Search Clusters]
        A4 --> F4[Microservices]
    end
```

## 🔒 Архитектура безопасности

```mermaid
graph TB
    A[Пользователь] --> B[CloudFlare]
    B --> C[Rate Limiting]
    C --> D[Next.js App]
    
    D --> E[JWT Validation]
    E --> F[API Routes]
    F --> G[Input Validation]
    G --> H[Business Logic]
    
    H --> I[Database]
    I --> J[Encrypted Storage]
    
    K[File Upload] --> L[Virus Scanning]
    L --> M[File Validation]
    M --> N[Secure Storage]
    
    O[Monitoring] --> P[Security Alerts]
    P --> Q[Incident Response]
```

## 📁 Архитектура хранения файлов

```mermaid
graph TB
    A[Пользователь] --> B[File Upload Component]
    B --> C[Upload API]
    C --> D[File Validation]
    D --> E[Cloudinary]
    
    E --> F[Image Processing]
    E --> G[Video Processing]
    E --> H[Thumbnail Generation]
    
    F --> I[CDN]
    G --> I
    H --> I
    
    I --> J[Пользователь]
    
    K[Database] --> L[File Metadata]
    L --> M[Access Control]
    M --> N[File URLs]
```

## 🔄 CI/CD Pipeline

```mermaid
graph LR
    A[GitHub] --> B[Vercel]
    B --> C[Build]
    C --> D[Tests]
    D --> E[Deploy Staging]
    E --> F[Integration Tests]
    F --> G[Deploy Production]
    
    H[Code Review] --> A
    I[Security Scan] --> D
    J[Performance Test] --> F
```

## 📊 Мониторинг и аналитика

```mermaid
graph TB
    A[Application] --> B[Logs]
    A --> C[Metrics]
    A --> D[Errors]
    
    B --> E[Winston Logger]
    C --> F[Vercel Analytics]
    D --> G[Sentry]
    
    E --> H[Log Aggregation]
    F --> I[Performance Dashboard]
    G --> J[Error Tracking]
    
    H --> K[Monitoring Dashboard]
    I --> K
    J --> K
```

## 🎯 Компонентная архитектура

```mermaid
graph TB
    subgraph "Presentation Layer"
        A[Pages] --> B[Components]
        B --> C[UI Components]
        C --> D[Hooks]
    end
    
    subgraph "API Layer"
        E[API Routes] --> F[Middleware]
        F --> G[Validation]
        G --> H[Authentication]
    end
    
    subgraph "Business Logic Layer"
        I[Services] --> J[Utils]
        J --> K[Types]
        K --> L[Validations]
    end
    
    subgraph "Data Layer"
        M[Prisma Client] --> N[Database]
        M --> O[Cache]
        M --> P[File Storage]
    end
    
    A --> E
    E --> I
    I --> M
```

---

*Создано: 2024-01-15*
*Обновлено: 2025-09-26*
*Версия: 1.1*
