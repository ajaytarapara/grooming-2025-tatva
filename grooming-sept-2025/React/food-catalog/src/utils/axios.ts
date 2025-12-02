import axios, { AxiosError, AxiosResponse, InternalAxiosRequestConfig } from 'axios';
import { getAuth } from './auth';
import toast from 'react-hot-toast';

const BASE_URL = process.env.REACT_APP_BACKEND_URL;

const api = axios.create({
  baseURL: BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor
api.interceptors.request.use(
  (config: InternalAxiosRequestConfig) => {
    const { token } = getAuth();
    // Ensure headers is not undefined
    config.headers = config.headers ?? {};

    if (token) {
      config.headers['Authorization'] = `Bearer ${token}`;
    }

    return config;
  },
  (error: AxiosError) => Promise.reject(error)
);

// Response interceptor
api.interceptors.response.use(
  (response: AxiosResponse) => {
    // Show toast for successful responses
    if (response) {
      if (response.data?.message) {
        toast.success(response.data.message);
      } else {
        toast.success('Request successful');
      }
    }
    return response.data;
  },
  (error: AxiosError<{ Message: string; statusCode: number }>) => {
    if (error.response) {
      toast.error(error.response.data.Message);
    }
    return Promise.reject(error);
  }
);

export default api;
