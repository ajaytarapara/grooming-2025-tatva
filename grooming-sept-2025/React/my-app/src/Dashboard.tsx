import React, {
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
} from "react";
import { ThemeContext } from "./context/themeContext";
import { TestContext } from "./context/textContext";
import { UserContext } from "./context/userContext";
import { useDispatch, useSelector } from "react-redux";
import { AppDispatch, RootState } from "./redux/store";
import { change } from "./redux/counterSlice";
import { find } from "./redux/userSlice";
import axios from "axios";
import { FixedSizeList as List } from 'react-window';

type DashboardProps = {
  name: string;
  age?: number;
};

type ChildProps = {
  func?: () => void;
  count: number;
  handleChildAction: () => void;
};

const ChildComponent = React.memo(
  ({ func, count, handleChildAction }: ChildProps) => {
    console.log("child heleo");
    return <p onClick={handleChildAction}>child{count}</p>;
  }
);

const data = [
  1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
];

export const Dashboard: React.FC<DashboardProps> = ({
  name,
  age = 18,
}: DashboardProps) => {
  const [count, setCount] = useState(0);
  const num = [1, 2, 3, 4, 5];
  const incr = () => {
    setCount((prev) => prev + 1);
  };
  const decr = () => {
    setCount((prev) => prev - 1);
  };
  const fetchUser = async () => {
    return await axios.get("https://jsonplaceholder.typicode.com/users");
  };
  useEffect(() => {
    const all = setInterval(() => incr(), 1000);
    if (refInput.current) {
      refInput.current.focus();
    }
    const getUsers = async () => {
      const response = await fetchUser();
      console.log("userss", response.data);
    };

    getUsers();
    return () => clearInterval(all);
  }, []);

  const refInput = useRef<HTMLInputElement>(null);
  const context = useContext(ThemeContext);
  const contextTest = useContext(TestContext);
  const userContext = useContext(UserContext);
  const MemoizedCount = useMemo(() => {
    return count + 600;
  }, []);

  const handleChildAction = useCallback(() => {
    alert(`Child clicked! Current count: ${count}`);
  }, []);

  const counterrr = useSelector((state: RootState) => state.counter.name);
  const dispatch = useDispatch<AppDispatch>();

  const user = useSelector((state: RootState) => state.users.users);

  return (
    <>
      Dashboard{name} {age}
      <p>cout: {count}</p>
      <button onClick={incr}>incr</button>
      <button onClick={decr}>dec</button>
      {num.map((num) => {
        return <div key={num}>{num}</div>;
      })}
      <div>
        <input
          type="text"
          name="name"
          ref={refInput}
          defaultValue={""}
          autoComplete="name"
        />
      </div>
      Theme:{context.theme ? "true" : "false"}
      {contextTest.name}
      <button onClick={context.toggleTheme}>ToggleTheme</button>
      <button onClick={contextTest.change}>TCName</button>
      <p>{MemoizedCount}</p>
      <ChildComponent
        count={MemoizedCount}
        handleChildAction={handleChildAction}
      />
      {<>{userContext.users[0].name}</>}
      {counterrr}
      <button onClick={() => dispatch(change())}> change redux</button>
      {user}
      <button onClick={() => dispatch(find())}>user </button>
      <List
        height={150} // viewport height
        itemCount={data.length} // total number of items
        itemSize={30} // height of each item
        width={200} // width of the list
      >
        {({ index, style }: { index: number; style: React.CSSProperties }) => (
          <div style={style}>
            {data[index]}
          </div>
        )}
      </List>
    </>
  );
};
