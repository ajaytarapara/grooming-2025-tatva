export type UserRole = 'USER' | 'ADMIN';

export const getAuth = () => {
  const token = localStorage.getItem('token');
  const role = localStorage.getItem('role') as UserRole | null;
  return { token, role };
};

export const setAuth = (token: string, role: string) => {
  localStorage.setItem('token', token);
  localStorage.setItem('role', role);
};

export const clearAuth = () => {
  localStorage.removeItem('token');
  localStorage.removeItem('role');
};
