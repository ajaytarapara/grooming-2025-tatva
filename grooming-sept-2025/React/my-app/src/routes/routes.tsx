import About from "../About";
import Home from "../Home";

export const routes = [
  {
    path: "/",
    element: <Home />,
    protected: false,
  },
  {
    path: "/home",
    element: <Home />,
    protected: false,
  },
  {
    path: "/about",
    element: <About />,
    protected: true,
  },
];
