import React, { createContext } from "react";

export const UserContext = createContext({
  users: [{ id: 1, name: "Alex" }],
});

export const UserProvider = ({ children }: { children: React.ReactNode }) => {
  const users = [{ id: 1, name: "Alex" }];
  return (
    <UserContext.Provider value={{ users }}>{children}</UserContext.Provider>
  );
};
