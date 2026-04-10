// 通知和提醒管理器

export interface ReminderEvent {
  id: string;
  title: string;
  date: string;
  time: string;
  reminderMinutes?: number;
}

// 请求通知权限
export async function requestNotificationPermission(): Promise<boolean> {
  if (!('Notification' in window)) {
    console.log('浏览器不支持通知功能');
    return false;
  }

  if (Notification.permission === 'granted') {
    return true;
  }

  if (Notification.permission !== 'denied') {
    const permission = await Notification.requestPermission();
    return permission === 'granted';
  }

  return false;
}

// 播放系统铃声
export function playReminderSound() {
  // 创建音频上下文
  const audioContext = new (window.AudioContext || (window as any).webkitAudioContext)();
  
  // 创建振荡器（生成铃声）
  const oscillator = audioContext.createOscillator();
  const gainNode = audioContext.createGain();
  
  oscillator.connect(gainNode);
  gainNode.connect(audioContext.destination);
  
  // 设置铃声参数
  oscillator.frequency.value = 800; // 频率 800Hz
  oscillator.type = 'sine'; // 正弦波
  
  // 设置音量淡入淡出
  const now = audioContext.currentTime;
  gainNode.gain.setValueAtTime(0, now);
  gainNode.gain.linearRampToValueAtTime(0.3, now + 0.1);
  gainNode.gain.linearRampToValueAtTime(0.3, now + 0.3);
  gainNode.gain.linearRampToValueAtTime(0, now + 0.4);
  
  // 播放铃声（重复3次）
  oscillator.start(now);
  oscillator.stop(now + 0.4);
  
  // 第二次
  setTimeout(() => {
    const osc2 = audioContext.createOscillator();
    const gain2 = audioContext.createGain();
    osc2.connect(gain2);
    gain2.connect(audioContext.destination);
    osc2.frequency.value = 1000;
    osc2.type = 'sine';
    const now2 = audioContext.currentTime;
    gain2.gain.setValueAtTime(0, now2);
    gain2.gain.linearRampToValueAtTime(0.3, now2 + 0.1);
    gain2.gain.linearRampToValueAtTime(0.3, now2 + 0.3);
    gain2.gain.linearRampToValueAtTime(0, now2 + 0.4);
    osc2.start(now2);
    osc2.stop(now2 + 0.4);
  }, 500);
  
  // 第三次
  setTimeout(() => {
    const osc3 = audioContext.createOscillator();
    const gain3 = audioContext.createGain();
    osc3.connect(gain3);
    gain3.connect(audioContext.destination);
    osc3.frequency.value = 800;
    osc3.type = 'sine';
    const now3 = audioContext.currentTime;
    gain3.gain.setValueAtTime(0, now3);
    gain3.gain.linearRampToValueAtTime(0.3, now3 + 0.1);
    gain3.gain.linearRampToValueAtTime(0.3, now3 + 0.3);
    gain3.gain.linearRampToValueAtTime(0, now3 + 0.4);
    osc3.start(now3);
    osc3.stop(now3 + 0.4);
  }, 1000);
}

// 显示浏览器通知
export function showNotification(title: string, body: string, eventId: string) {
  if (Notification.permission === 'granted') {
    const notification = new Notification(title, {
      body,
      icon: '/favicon.ico',
      badge: '/favicon.ico',
      tag: eventId,
      requireInteraction: true, // 需要用户交互才能关闭
      // renotify: true, // 允许重新通知 - 注释掉，因为该属性不在 NotificationOptions 类型中
    });

    notification.onclick = () => {
      window.focus();
      notification.close();
    };

    return notification;
  }
  return null;
}

// 尝试唤醒屏幕（使用 Wake Lock API）
let wakeLock: any = null;

export async function requestWakeLock() {
  if ('wakeLock' in navigator) {
    try {
      wakeLock = await (navigator as any).wakeLock.request('screen');
      console.log('屏幕保持唤醒');
      
      // 监听唤醒锁释放
      wakeLock.addEventListener('release', () => {
        console.log('屏幕唤醒锁已释放');
      });
      
      return true;
    } catch (err: any) {
      console.error(`无法获取屏幕唤醒锁: ${err.name}, ${err.message}`);
      return false;
    }
  } else {
    console.log('浏览器不支持 Wake Lock API');
    return false;
  }
}

// 释放唤醒锁
export async function releaseWakeLock() {
  if (wakeLock !== null) {
    try {
      await wakeLock.release();
      wakeLock = null;
      console.log('屏幕唤醒锁已释放');
    } catch (err) {
      console.error('释放唤醒锁失败:', err);
    }
  }
}

// 检查是否应该触发提醒
export function shouldTriggerReminder(event: ReminderEvent, triggeredIds: Set<string>): boolean {
  // 如果已经触发过，跳过
  if (triggeredIds.has(event.id)) {
    return false;
  }

  // 如果没有设置提醒时间，跳过
  if (!event.reminderMinutes) {
    return false;
  }

  // 计算事件时间和提醒时间
  const eventDateTime = new Date(`${event.date}T${event.time}`);
  const reminderTime = new Date(eventDateTime.getTime() - event.reminderMinutes * 60 * 1000);
  const now = new Date();

  // 检查是否到达提醒时间（允许1分钟的误差）
  const timeDiff = reminderTime.getTime() - now.getTime();
  return timeDiff <= 0 && timeDiff > -60000;
}

// 触发提醒
export async function triggerReminder(event: ReminderEvent) {
  console.log(`触发提醒: ${event.title}`);
  
  // 播放铃声
  playReminderSound();
  
  // 显示通知
  const eventDateTime = new Date(`${event.date}T${event.time}`);
  const timeStr = eventDateTime.toLocaleString('zh-CN', {
    month: 'long',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  });
  
  showNotification(
    `📅 日程提醒: ${event.title}`,
    `时间: ${timeStr}\n提前 ${event.reminderMinutes} 分钟提醒`,
    event.id
  );
  
  // 尝试唤醒屏幕
  await requestWakeLock();
  
  // 30秒后释放唤醒锁
  setTimeout(() => {
    releaseWakeLock();
  }, 30000);
}
