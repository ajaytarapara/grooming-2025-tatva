// src/components/Loader.tsx
import React from 'react';

const Loader: React.FC = () => {
  return (
    <div
      style={{
        position: 'fixed',
        top: 0,
        left: 0,
        width: '100vw',
        height: '100vh',
        background: 'rgba(0,0,0,0.3)',
        display: 'flex',
        justifyContent: 'center',
        alignItems: 'center',
        zIndex: 9999,
      }}
    >
      <div className="loader">
        {/* You can use a spinner library or CSS animation */}
        <div style={{ fontSize: '2rem', color: '#fff' }}>Loading...</div>
      </div>
    </div>
  );
};

export default Loader;
