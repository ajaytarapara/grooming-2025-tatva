import { createSlice } from "@reduxjs/toolkit";

const initialState = {
  users: "users",
};

export const userSlice = createSlice({
  name: "user",
  initialState,
  reducers: {
    find: (state) => {
      state.users = "AJjjajayy";
    },
  },
});

export const { find } = userSlice.actions;
