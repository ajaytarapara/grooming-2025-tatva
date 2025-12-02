import { createSlice } from "@reduxjs/toolkit";

const initialState = {
  name: "ajay",
};

export const counterSlice = createSlice({
  name: "counter",
  initialState,
  reducers: {
    change: (state) => {
      state.name = "sagar";
    },
  },
});

export const { change } = counterSlice.actions;
export default counterSlice.reducer;
