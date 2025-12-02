import { createContext, useState } from "react";

type Values = {
  name: string;
  change: () => void;
};

export const TestContext = createContext<Values>({
  name: "Rahul",
  change: () => {},
});

export const TestProvider = ({ children }: { children: React.ReactNode }) => {
  const [name, setName] = useState("");
  const change = () => {
    setName("AJya");
  };
  return (
    <TestContext.Provider value={{ name, change }}>
      {children}
    </TestContext.Provider>
  );
};
