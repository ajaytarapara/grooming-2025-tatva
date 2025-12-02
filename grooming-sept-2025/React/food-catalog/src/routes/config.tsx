import { lazy } from 'react';

const Home = lazy(() => import('../pages/Home'));
const About = lazy(() => import('../pages/About'));
const UserDashboard = lazy(() => import('../pages/UserDashboard'));
const AdminDashboard = lazy(() => import('../pages/AdminDashboard'));
const Login = lazy(() => import('../pages/Login'));

// Routes configuration
export const publicRoutes = [
  { path: '/', element: <Home /> },
  { path: '/about', element: <About /> },
  { path: '/login', element: <Login /> },
];

export const userRoutes = [{ path: '/user/dashboard', element: <UserDashboard /> }];

export const adminRoutes = [{ path: '/admin/dashboard', element: <AdminDashboard /> }];
