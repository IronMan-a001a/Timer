export const getUsers = () => JSON.parse(localStorage.getItem('users') || '[]');
export const saveUser = (user: any) => {
  const users = getUsers();
  users.push(user);
  localStorage.setItem('users', JSON.stringify(users));
};
export const getCurrentUser = () => JSON.parse(localStorage.getItem('currentUser') || 'null');
export const setCurrentUser = (user: any) => localStorage.setItem('currentUser', JSON.stringify(user));
export const logoutUser = () => localStorage.removeItem('currentUser');

export const getTasks = (email: string) => JSON.parse(localStorage.getItem(`tasks_${email}`) || '[]');
export const saveTasks = (email: string, tasks: any[]) => localStorage.setItem(`tasks_${email}`, JSON.stringify(tasks));

export const getSettings = (email: string) => JSON.parse(localStorage.getItem(`settings_${email}`) || '{"wakeLockEnabled": false, "notificationsEnabled": true, "defaultOffset": 5}');
export const saveSettings = (email: string, settings: any) => localStorage.setItem(`settings_${email}`, JSON.stringify(settings));
