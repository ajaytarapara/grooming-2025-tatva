import React, { useState } from "react";
import { ThemeContext } from "./themeContext";
export const ThemeProvider = ({ children }: { children: React.ReactNode }) => {
  const [theme, setTheme] = useState(false);
  const toggleTheme = () => {
    setTheme((theme) => !theme);
  };
  return (
    <ThemeContext.Provider value={{ theme, toggleTheme }}>
      {children}
    </ThemeContext.Provider>
  );
};
