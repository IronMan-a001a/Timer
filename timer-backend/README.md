# Timer Backend API

Node.js + Express 后端服务（JSON文件存储）

## 环境要求

- Node.js 18+

## 安装

```bash
cd timer-backend
npm install
```

## 运行

```bash
npm start
```

服务器启动在 http://localhost:3000

## API 接口

### 用户接口

| 方法 | 路径 | 说明 |
|-----|------|------|
| POST | /api/register | 注册用户 |
| POST | /api/login | 用户登录 |
| GET | /api/events | 获取日程列表 |
| POST | /api/events | 添加日程 |
| PUT | /api/events/:id | 更新日程 |
| DELETE | /api/events/:id | 删除日程 |
| GET | /api/health | 健康检查 |

### 请求示例

**注册**
```json
POST /api/register
{
  "username": "test",
  "password": "123456",
  "email": "test@example.com"
}
```

**登录**
```json
POST /api/login
{
  "username": "test",
  "password": "123456"
}
```

**添加日程 (需携带 Token)**
```json
POST /api/events
Headers: { "Authorization": "Bearer <token>" }
{
  "title": "会议",
  "date": "2024-04-06",
  "time": "14:00",
  "description": "项目讨论"
}
```

## 数据存储

数据存储在 `data.json` 文件中，包含：
- 用户信息（密码加密存储）
- 日程信息

## 部署到云端

### Railway (推荐，免费)
1. 上传代码到 GitHub
2. 连接 Railway
3. 部署

### Render
1. 创建 Web Service
2. 连接 GitHub 仓库
3. 设置 start command: `npm start`
