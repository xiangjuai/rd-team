# DATABASE_SCHEMA_SPEC 模板

> 本文件由 software-architect 在产出 DATABASE_SCHEMA_SPEC.md 时作为格式参考读取。

## 3. `docs/DATABASE_SCHEMA_SPEC.md` — 数据库Schema

```markdown
# 数据库Schema

## 通用规范
- **数据库**：[PostgreSQL / MySQL]
- **字符集**：UTF-8（MySQL: utf8mb4）
- **命名规范**：表名 snake_case 复数，字段名 snake_case 单数
- **主键**：统一使用自增 `id`
- **时间戳**：每张表包含 `created_at`、`updated_at`

---

## 实体关系图（ER Diagram）

```
┌─────────────┐       ┌─────────────┐
│   users     │       │   posts     │
├─────────────┤       ├─────────────┤
│ id (PK)     │──┐    │ id (PK)     │
│ name        │  │    │ title       │
│ email       │  └───>│ user_id (FK)│
│ created_at  │       │ content     │
│ updated_at  │       │ created_at  │
└─────────────┘       │ updated_at  │
                      └─────────────┘
```

---

## 表定义

### 1. users — 用户表

| 字段 | 类型 | 约束 | 默认值 | 说明 |
|------|------|------|--------|------|
| `id` | SERIAL / INT AUTO_INCREMENT | PRIMARY KEY | - | 主键 |
| `name` | VARCHAR(100) | NOT NULL | - | 用户名 |
| `email` | VARCHAR(255) | NOT NULL, UNIQUE | - | 邮箱 |
| `password_hash` | VARCHAR(255) | NOT NULL | - | 密码哈希 |
| `created_at` | TIMESTAMP | NOT NULL | CURRENT_TIMESTAMP | 创建时间 |
| `updated_at` | TIMESTAMP | NOT NULL | CURRENT_TIMESTAMP | 更新时间 |

**索引**：
- `idx_users_email` UNIQUE on (`email`)
- `idx_users_created_at` on (`created_at`)

---

[按此格式定义每张表]

---

## 版本
- 版本：1.0.0
- 创建日期：[YYYY-MM-DD]

### 变更日志
| 版本 | 日期 | 变更内容 | 原因 |
|------|------|----------|------|
```