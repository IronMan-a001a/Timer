// 本地用户数据库 - 使用 localStorage 实现
// 数据库名称: "日程提示软件_用户本地数据库"

const DB_PREFIX = '日程提示软件_DB_';
const USERS_KEY = `${DB_PREFIX}users`;
const EVENTS_KEY = `${DB_PREFIX}events`;
const SESSIONS_KEY = `${DB_PREFIX}sessions`;

// ============== 数据结构 ==============

export interface User {
  username: string;
  password: string;
  email: string;
  createdAt: number;
}

export interface Event {
  id: string;
  username: string; // 关联到用户
  title: string;
  date: string;
  time: string;
  description?: string;
  reminderMinutes?: number;
  createdAt: number;
}

export interface Session {
  username: string;
  loginTime: number;
  lastActivity: number;
}

// ============== 初始化数据库 ==============

export function initDatabase(): void {
  // 如果数据库不存在，创建空数据库
  if (!localStorage.getItem(USERS_KEY)) {
    localStorage.setItem(USERS_KEY, JSON.stringify([]));
    console.log('✅ 用户表已创建');
  }
  if (!localStorage.getItem(EVENTS_KEY)) {
    localStorage.setItem(EVENTS_KEY, JSON.stringify([]));
    console.log('✅ 日程表已创建');
  }
  if (!localStorage.getItem(SESSIONS_KEY)) {
    localStorage.setItem(SESSIONS_KEY, JSON.stringify([]));
    console.log('✅ 会话表已创建');
  }
  console.log('📦 本地数据库"日程提示软件_用户本地数据库"已就绪');
}

// ============== 用户管理 ==============

// 获取所有用户
function getAllUsers(): User[] {
  const data = localStorage.getItem(USERS_KEY);
  return data ? JSON.parse(data) : [];
}

// 保存所有用户
function saveAllUsers(users: User[]): void {
  localStorage.setItem(USERS_KEY, JSON.stringify(users));
}

// 注册新用户
export function registerUser(
  username: string,
  password: string,
  email: string
): { success: boolean; message: string } {
  initDatabase();
  
  const users = getAllUsers();
  
  // 检查用户名是否已存在
  if (users.some(u => u.username === username)) {
    return { success: false, message: '用户名已存在' };
  }
  
  // 添加新用户
  const newUser: User = {
    username,
    password,
    email,
    createdAt: Date.now(),
  };
  
  users.push(newUser);
  saveAllUsers(users);
  
  console.log(`✅ 用户 "${username}" 注册成功`);
  return { success: true, message: '注册成功' };
}

// 用户登录验证
export function loginUser(
  username: string,
  password: string
): { success: boolean; message: string; user?: { username: string; email: string } } {
  initDatabase();
  
  const users = getAllUsers();
  const user = users.find(u => u.username === username);
  
  if (!user) {
    return { success: false, message: '用户名不存在' };
  }
  
  if (user.password !== password) {
    return { success: false, message: '密码错误' };
  }
  
  // 添加会话记录
  addSession(username);
  
  console.log(`✅ 用户 "${username}" 登录成功`);
  return {
    success: true,
    message: '登录成功',
    user: { username: user.username, email: user.email },
  };
}

// 获取用户信息
export function getUser(username: string): User | null {
  const users = getAllUsers();
  return users.find(u => u.username === username) || null;
}

// ============== 日程管理 ==============

// 获取所有日程
function getAllEvents(): Event[] {
  const data = localStorage.getItem(EVENTS_KEY);
  return data ? JSON.parse(data) : [];
}

// 保存所有日程
function saveAllEvents(events: Event[]): void {
  localStorage.setItem(EVENTS_KEY, JSON.stringify(events));
}

// 添加日程
export function addEvent(
  username: string,
  eventData: {
    title: string;
    date: string;
    time: string;
    description?: string;
    reminderMinutes?: number;
  }
): { success: boolean; message: string; eventId?: string } {
  initDatabase();
  
  const events = getAllEvents();
  
  const eventId = `event_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
  const newEvent: Event = {
    id: eventId,
    username,
    ...eventData,
    createdAt: Date.now(),
  };
  
  events.push(newEvent);
  saveAllEvents(events);
  
  console.log(`✅ 日程 "${eventData.title}" 已添加`);
  return { success: true, message: '日程添加成功', eventId };
}

// 获取某个用户的所有日程
export function getUserEvents(username: string): Event[] {
  initDatabase();
  const events = getAllEvents();
  return events.filter(e => e.username === username);
}

// 更新日程
export function updateEvent(
  eventId: string,
  updates: Partial<{
    title: string;
    date: string;
    time: string;
    description?: string;
    reminderMinutes?: number;
  }>
): { success: boolean; message: string } {
  initDatabase();
  
  const events = getAllEvents();
  const index = events.findIndex(e => e.id === eventId);
  
  if (index === -1) {
    return { success: false, message: '日程不存在' };
  }
  
  events[index] = { ...events[index], ...updates };
  saveAllEvents(events);
  
  console.log(`✅ 日程已更新`);
  return { success: true, message: '日程更新成功' };
}

// 删除日程
export function deleteEvent(eventId: string): { success: boolean; message: string } {
  initDatabase();
  
  const events = getAllEvents();
  const filtered = events.filter(e => e.id !== eventId);
  
  if (events.length === filtered.length) {
    return { success: false, message: '日程不存在' };
  }
  
  saveAllEvents(filtered);
  
  console.log(`✅ 日程已删除`);
  return { success: true, message: '日程删除成功' };
}

// 删除某个用户的所有日程
export function deleteAllUserEvents(username: string): { success: boolean; message: string } {
  initDatabase();
  
  const events = getAllEvents();
  const filtered = events.filter(e => e.username !== username);
  saveAllEvents(filtered);
  
  const deletedCount = events.length - filtered.length;
  console.log(`✅ 已删除 ${deletedCount} 个日程`);
  
  return { success: true, message: `已删除 ${deletedCount} 个日程` };
}

// ============== 会话管理 ==============

// 获取所有会话
function getAllSessions(): Session[] {
  const data = localStorage.getItem(SESSIONS_KEY);
  return data ? JSON.parse(data) : [];
}

// 保存所有会话
function saveAllSessions(sessions: Session[]): void {
  localStorage.setItem(SESSIONS_KEY, JSON.stringify(sessions));
}

// 添加会话
export function addSession(username: string): void {
  initDatabase();
  const sessions = getAllSessions();
  
  // 检查是否已经有该用户的会话
  const existingIndex = sessions.findIndex(s => s.username === username);
  
  const now = Date.now();
  const newSession: Session = {
    username,
    loginTime: now,
    lastActivity: now,
  };
  
  if (existingIndex >= 0) {
    // 更新现有会话
    sessions[existingIndex] = newSession;
  } else {
    // 添加新会话
    sessions.push(newSession);
  }
  
  saveAllSessions(sessions);
}

// 更新会话活动时间
export function updateSessionActivity(username: string): void {
  initDatabase();
  const sessions = getAllSessions();
  const session = sessions.find(s => s.username === username);
  
  if (session) {
    session.lastActivity = Date.now();
    saveAllSessions(sessions);
  }
}

// 移除会话（登出）
export function removeSession(username: string): void {
  initDatabase();
  const sessions = getAllSessions();
  const filtered = sessions.filter(s => s.username !== username);
  saveAllSessions(filtered);
  console.log(`✅ 用户 "${username}" 已登出`);
}

// 获取所有活跃会话（最近30分钟有活动）
export function getActiveSessions(): Session[] {
  initDatabase();
  const sessions = getAllSessions();
  const thirtyMinutesAgo = Date.now() - (30 * 60 * 1000);
  
  return sessions.filter(s => s.lastActivity > thirtyMinutesAgo);
}

// 获取所有会话（不管是否活跃）
export function getAllActiveSessions(): Session[] {
  initDatabase();
  return getAllSessions();
}

// 清理过期会话（超过24小时无活动）
export function cleanupExpiredSessions(): void {
  initDatabase();
  const sessions = getAllSessions();
  const oneDayAgo = Date.now() - (24 * 60 * 60 * 1000);
  
  const activeSessions = sessions.filter(s => s.lastActivity > oneDayAgo);
  saveAllSessions(activeSessions);
  
  const removed = sessions.length - activeSessions.length;
  if (removed > 0) {
    console.log(`🧹 已清理 ${removed} 个过期会话`);
  }
}

// ============== 管理员功能 ==============

// 获取所有用户（管理员用）
export function getAllUsersForAdmin(): User[] {
  initDatabase();
  return getAllUsers();
}

// 获取用户统计信息
export function getUserStats(username: string) {
  const events = getUserEvents(username);
  const sessions = getAllSessions();
  const userSession = sessions.find(s => s.username === username);
  
  return {
    username,
    totalEvents: events.length,
    isLoggedIn: !!userSession,
    lastActivity: userSession?.lastActivity,
    loginTime: userSession?.loginTime,
  };
}

// 获取所有用户的统计信息
export function getAllUsersStats() {
  initDatabase();
  const users = getAllUsers();
  const sessions = getAllSessions();
  
  return users.map(user => {
    const events = getUserEvents(user.username);
    const userSession = sessions.find(s => s.username === user.username);
    
    return {
      username: user.username,
      email: user.email,
      createdAt: user.createdAt,
      totalEvents: events.length,
      isLoggedIn: !!userSession,
      lastActivity: userSession?.lastActivity,
      loginTime: userSession?.loginTime,
    };
  });
}

// ============== 数据导出/导入 ==============

// 导出用户数据
export function exportUserData(username: string) {
  const user = getUser(username);
  const events = getUserEvents(username);
  
  return {
    user,
    events,
    exportDate: new Date().toISOString(),
  };
}

// 导出为JSON文件
export function exportToFile(username: string): void {
  const data = exportUserData(username);
  const blob = new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = `日程数据_${username}_${new Date().toISOString().split('T')[0]}.json`;
  a.click();
  URL.revokeObjectURL(url);
  
  console.log('✅ 数据已导出到文件');
}

// 清空整个数据库（慎用）
export function clearAllData(): { success: boolean; message: string } {
  localStorage.removeItem(USERS_KEY);
  localStorage.removeItem(EVENTS_KEY);
  localStorage.removeItem(SESSIONS_KEY);
  initDatabase();
  
  console.log('⚠️ 数据库已清空');
  return { success: true, message: '数据库已清空' };
}

// 获取数据库统计信息
export function getDatabaseStats() {
  initDatabase();
  
  const users = getAllUsers();
  const events = getAllEvents();
  const sessions = getAllSessions();
  const activeSessions = getActiveSessions();
  
  return {
    databaseName: '日程提示软件_用户本地数据库',
    totalUsers: users.length,
    totalEvents: events.length,
    totalSessions: sessions.length,
    activeSessions: activeSessions.length,
    storageKeys: Object.keys(localStorage).filter(k => k.startsWith(DB_PREFIX)),
  };
}

// 自动初始化数据库
initDatabase();