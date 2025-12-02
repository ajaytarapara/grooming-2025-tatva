import React, { JSX } from 'react';
import { Link } from 'react-router-dom';
import { getAuth } from '../utils/auth';
import { publicRoutes, userRoutes, adminRoutes } from '../routes/config';

interface RouteItem {
  path: string;
  element: JSX.Element;
}

const Navbar: React.FC = () => {
  const { token, role } = getAuth();

  let routesToShow: RouteItem[] = [];

  if (token) {
    // Show only role-based routes
    if (role === 'USER') routesToShow = [...userRoutes];
    if (role === 'ADMIN') routesToShow = [...adminRoutes];
  } else {
    // Show public routes if not logged in
    routesToShow = [...publicRoutes];
  }
  return (
    <nav className="bg-gray-800 text-white p-4 flex gap-4">
      {routesToShow.map(({ path }) => {
        const label =
          path === '/'
            ? 'Home'
            : path
                .replace('/', '')
                .replace('-', ' ')
                .replace(/^\w/, (c) => c.toUpperCase());

        return (
          <Link key={path} to={path} className="hover:text-yellow-400">
            {label}
          </Link>
        );
      })}
    </nav>
  );
};

export default Navbar;
