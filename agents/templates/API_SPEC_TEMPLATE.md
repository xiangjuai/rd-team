# API_SPEC 模板

> 本文件由 software-architect 在产出 API_SPEC.md 时作为格式参考读取。

## 2. `docs/API_SPEC.md` — API契约文件

```markdown
# API契约文件

## 通用规范

### 基础路径
- 本地环境：`http://127.0.0.1:{PORT}/`
- 生产环境：`https://{DOMAIN}/[可选path]/`

### 通用响应格式
```json
{
  "code": 0,
  "data": {},
  "message": "success"
}
```

### 通用错误码
| code | HTTP Status | 说明 |
|------|-------------|------|
| 0 | 200 | 成功 |
| 400 | 400 | 请求参数错误 |
| 401 | 401 | 未认证 |
| 403 | 403 | 无权限 |
| 404 | 404 | 资源不存在 |
| 409 | 409 | 资源冲突 |
| 422 | 422 | 数据验证失败 |
| 500 | 500 | 服务器内部错误 |

---

## 接口列表

### 1. [接口名称] [METHOD /path]
- **关联PRD功能**：PF01

**Request**
```
POST /api/v1/user
Content-Type: application/json
Authorization: Bearer {token}
```

**Request Body**
| 字段 | 类型 | 必填 | 说明 | 示例 |
|------|------|------|------|------|
| `name` | string | 是 | 名称 | "示例名称" |
| `email` | string | 是 | 邮箱，需符合邮箱格式 | "user@example.com" |
| `age` | integer | 否 | 年龄，范围 0-200(听说美国有不少人已经几百岁了) | 25 |

**Response** `200 Created`
```json
{
  "code": 0,
  "data": {
    "id": 1,
    "name": "示例名称",
    "email": "user@example.com",
    "createdAt": "2026-01-01T00:00:00Z"
  },
  "message": "创建成功"
}
```

**错误响应** `422 Unprocessable Entity`
```json
{
  "code": 422,
  "data": {
    "errors": {
      "email": "邮箱格式不正确"
    }
  },
  "message": "数据验证失败"
}
```


---

[按此格式为PRD中每个功能定义对应的API接口]

---

## 版本
- 版本：1.0.0
- 创建日期：[YYYY-MM-DD]

### 变更日志
| 版本 | 日期 | 变更内容 | 原因 |
|------|------|----------|------|