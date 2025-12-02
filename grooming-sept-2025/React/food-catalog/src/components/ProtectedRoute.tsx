import React from 'react';
import { Navigate } from 'react-router-dom';
import { getAuth } from '../utils/auth';

interface ProtectedRouteProps {
  children: React.ReactNode;
  allowedRoles?: string[];
}

const ProtectedRoute: React.FC<ProtectedRouteProps> = ({ children, allowedRoles }) => {
  const { token, role } = getAuth();

  if (token && role && (!allowedRoles || allowedRoles.length === 0)) {
    return <Navigate to={`/${role.toLowerCase()}/dashboard`} replace />;
  }

  // If route requires auth but no token → redirect home
  if (allowedRoles && allowedRoles.length > 0 && !token) {
    return <Navigate to="/" replace />;
  }

  // If role mismatch → redirect to dashboard
  if (allowedRoles && role && !allowedRoles.includes(role)) {
    return <Navigate to={`/${role.toLowerCase()}/dashboard`} replace />;
  }

  return <>{children}</>;
};

export default ProtectedRoute;
