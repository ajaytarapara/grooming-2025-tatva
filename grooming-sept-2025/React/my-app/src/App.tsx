import { BrowserRouter, Link, Route, Routes } from "react-router-dom";
import "./App.css";
import { TestProvider } from "./context/textContext";
import { ThemeProvider } from "./context/themeContextProvider";
import { Dashboard } from "./Dashboard";
import { UserProvider } from "./context/userContext";
import { Provider } from "react-redux";
import { store } from "./redux/store";

const Home: React.FC = () => <h2>Home Page</h2>;
const About: React.FC = () => <h2>About Page</h2>;

function App() {
  return (
    <Provider store={store}>
      <div className="App">
        <ThemeProvider>
          <TestProvider>
            <UserProvider>
              <BrowserRouter>
                <Link to="/about">About</Link>
                <Link to="/dashboard">Dashboard</Link>
                <Link to="/">Null Route</Link>
                <Routes>
                  <Route path="/" element={<Home />} />
                  <Route
                    path="/dashboard"
                    element={<Dashboard name="dash" age={34} />}
                  />
                  <Route path="/about" element={<About />} />
                </Routes>
              </BrowserRouter>
            </UserProvider>
          </TestProvider>
        </ThemeProvider>
      </div>
    </Provider>
  );
}

export default App;
