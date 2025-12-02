import React from 'react';
import { BrowserRouter as Router } from 'react-router-dom';
import Navbar from './components/Navbar';
import RoleBasedRoutes from './routes/RoleBasedRoutes';
import { Toaster } from 'react-hot-toast';
import { useAppSelector } from './store';
import Loader from './components/Loader';

const App: React.FC = () => {
  const { loading } = useAppSelector((state) => state.auth);
  return (
    <Router>
      {loading && <Loader />}
      <Navbar />
      <Toaster position="top-right" reverseOrder={false} />
      <RoleBasedRoutes />
    </Router>
  );
};

export default App;
