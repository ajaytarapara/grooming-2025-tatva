import React, { Suspense } from 'react';
import { Routes, Route, Navigate } from 'react-router-dom';
import { publicRoutes, userRoutes, adminRoutes } from './config';
import ProtectedRoute from '../components/ProtectedRoute';
import { getAuth } from '../utils/auth';

const RoleBasedRoutes: React.FC = () => {
  const { token, role } = getAuth();

  return (
    <Suspense fallback={<div>Loading...</div>}>
      <Routes>
        {/* Public routes */}
        {publicRoutes.map(({ path, element }, idx) => (
          <Route key={idx} path={path} element={<ProtectedRoute>{element}</ProtectedRoute>} />
        ))}

        {/* User routes */}
        {userRoutes.map(({ path, element }, idx) => (
          <Route
            key={idx}
            path={path}
            element={<ProtectedRoute allowedRoles={['USER']}>{element}</ProtectedRoute>}
          />
        ))}

        {/* Admin routes */}
        {adminRoutes.map(({ path, element }, idx) => (
          <Route
            key={idx}
            path={path}
            element={<ProtectedRoute allowedRoles={['ADMIN']}>{element}</ProtectedRoute>}
          />
        ))}

        {/* Redirect root based on token + role */}
        <Route
          path="/"
          element={
            token ? (
              <Navigate to={`/${role?.toLowerCase()}/dashboard`} replace />
            ) : (
              publicRoutes.find((r) => r.path === '/')?.element
            )
          }
        />

        {/* Catch-all */}
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </Suspense>
  );
};

export default RoleBasedRoutes;
