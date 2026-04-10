const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;
const JWT_SECRET = 'timer_app_secret_key_2024';
const DATA_FILE = path.join(__dirname, 'data.json');

let requestCount = 0;
let startTime = Date.now();

app.use(cors());
app.use(express.json());

app.get('/', (req, res) => {
  res.json({ message: 'Timer API Backend', version: '1.0.0' });
});

function readData() {
  if (!fs.existsSync(DATA_FILE)) {
    const initialData = { users: [], events: [] };
    fs.writeFileSync(DATA_FILE, JSON.stringify(initialData, null, 2));
    return initialData;
  }
  const content = fs.readFileSync(DATA_FILE, 'utf-8');
  return JSON.parse(content);
}

function writeData(data) {
  fs.writeFileSync(DATA_FILE, JSON.stringify(data, null, 2));
}

function findUser(username) {
  const data = readData();
  return data.users.find(u => u.username === username);
}

function findEventById(id) {
  const data = readData();
  return data.events.find(e => e.id === id);
}

function generateId() {
  return `event_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
}

const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({ success: false, message: '未授权' });
  }

  jwt.verify(token, JWT_SECRET, (err, user) => {
    if (err) {
      return res.status(403).json({ success: false, message: '令牌无效' });
    }
    req.user = user;
    next();
  });
};

app.post('/api/register', async (req, res) => {
  try {
    const { username, password, email } = req.body;

    if (!username || !password || !email) {
      return res.status(400).json({ success: false, message: '请填写所有字段' });
    }

    const data = readData();
    
    if (data.users.find(u => u.username === username)) {
      return res.status(400).json({ success: false, message: '用户名已存在' });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const newUser = {
      username,
      password: hashedPassword,
      email,
      createdAt: Date.now(),
    };

    data.users.push(newUser);
    writeData(data);

    res.status(201).json({ success: true, message: '注册成功' });
  } catch (error) {
    console.error('Register error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

app.post('/api/login', async (req, res) => {
  try {
    const { username, password } = req.body;

    if (!username || !password) {
      return res.status(400).json({ success: false, message: '请填写用户名和密码' });
    }

    const user = findUser(username);
    if (!user) {
      return res.status(400).json({ success: false, message: '用户名不存在' });
    }

    const isPasswordValid = await bcrypt.compare(password, user.password);
    if (!isPasswordValid) {
      return res.status(400).json({ success: false, message: '密码错误' });
    }

    const token = jwt.sign({ username: user.username }, JWT_SECRET, { expiresIn: '7d' });

    res.json({
      success: true,
      message: '登录成功',
      token,
      user: { username: user.username, email: user.email },
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

app.get('/api/events', authenticateToken, (req, res) => {
  try {
    const data = readData();
    const events = data.events.filter(e => e.username === req.user.username);
    events.sort((a, b) => b.createdAt - a.createdAt);
    res.json({ success: true, events });
  } catch (error) {
    console.error('Get events error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

app.post('/api/events', authenticateToken, (req, res) => {
  try {
    const { title, date, time, description, reminderMinutes } = req.body;

    if (!title || !date || !time) {
      return res.status(400).json({ success: false, message: '请填写标题、日期和时间' });
    }

    const data = readData();

    const newEvent = {
      id: generateId(),
      username: req.user.username,
      title,
      date,
      time,
      description,
      reminderMinutes,
      createdAt: Date.now(),
    };

    data.events.push(newEvent);
    writeData(data);

    res.status(201).json({ success: true, message: '日程添加成功', event: newEvent });
  } catch (error) {
    console.error('Add event error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

app.put('/api/events/:id', authenticateToken, (req, res) => {
  try {
    const { id } = req.params;
    const updates = req.body;

    const data = readData();
    const eventIndex = data.events.findIndex(e => e.id === id && e.username === req.user.username);

    if (eventIndex === -1) {
      return res.status(404).json({ success: false, message: '日程不存在' });
    }

    data.events[eventIndex] = { ...data.events[eventIndex], ...updates };
    writeData(data);

    res.json({ success: true, message: '日程更新成功', event: data.events[eventIndex] });
  } catch (error) {
    console.error('Update event error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

app.delete('/api/events/:id', authenticateToken, (req, res) => {
  try {
    const { id } = req.params;

    const data = readData();
    const eventIndex = data.events.findIndex(e => e.id === id && e.username === req.user.username);

    if (eventIndex === -1) {
      return res.status(404).json({ success: false, message: '日程不存在' });
    }

    data.events.splice(eventIndex, 1);
    writeData(data);

    res.json({ success: true, message: '日程删除成功' });
  } catch (error) {
    console.error('Delete event error:', error);
    res.status(500).json({ success: false, message: '服务器错误' });
  }
});

app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', message: 'Timer API is running' });
});

app.use((req, res, next) => {
  requestCount++;
  next();
});

setInterval(() => {
  const uptime = Date.now() - startTime;
  const uptimeMinutes = Math.floor(uptime / 60000);
  const uptimeSeconds = Math.floor((uptime % 60000) / 1000);
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log(`📊 [${new Date().toLocaleString()}] 每分钟日志报告`);
  console.log(`⏱️  服务运行时长: ${uptimeMinutes}分 ${uptimeSeconds}秒`);
  console.log(`📈 本分钟请求数: ${requestCount}`);
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  requestCount = 0;
}, 60000);

app.listen(PORT, () => {
  console.log(`🚀 Timer Backend running on http://localhost:${PORT}`);
  console.log(`📁 Data stored in: ${DATA_FILE}`);
});
