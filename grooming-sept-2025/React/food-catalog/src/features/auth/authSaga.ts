import { call, put, takeLatest } from 'redux-saga/effects';
import { loginRequest, loginStart, loginSuccess, loginFailure } from './authSlice';
import api from '../../utils/axios';
import { AxiosError } from 'axios';
interface ErrorResponse {
  Message: string;
}
const loginApi = async (username: string, password: string) => {
  const response = await api.post('/Auth/login', { username, password });
  return response.data;
};

function* handleLogin(action: ReturnType<typeof loginRequest>) {
  try {
    yield put(loginStart());
    const { username, password } = action.payload;

    const data: { token: string; role: string; username: string } = yield call(
      loginApi,
      username,
      password
    );

    yield put(loginSuccess(data));
    localStorage.setItem('token', data.token);
    localStorage.setItem('role', data.role);
    localStorage.setItem('username', data.username);
  } catch (err: unknown) {
    let message = 'Something went wrong';
    if ((err as AxiosError<ErrorResponse>)?.response?.data) {
      message = (err as AxiosError<ErrorResponse>).response!.data.Message || message;
    } else if (err instanceof Error) {
      message = err.message;
    }
    yield put(loginFailure(message));
  }
}

export default function* authSaga() {
  yield takeLatest(loginRequest.type, handleLogin);
}
