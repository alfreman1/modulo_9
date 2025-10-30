import { defineStore } from "pinia";
import axios from "axios";

export interface User {
  id: string;
  email: string;
  name: string;
}

export const useAuthStore = defineStore("auth", {
  state: () => ({
    user: null as User | null,
    token: null as string | null,
    isAuthenticated: false,
  }),

  actions: {
    setToken(token: string) {
      this.token = token;
      this.isAuthenticated = true;
      localStorage.setItem("token", token);
      axios.defaults.headers.common["Authorization"] = `Bearer ${token}`;
    },

    setUser(user: User) {
      this.user = user;
    },

    async login(email: string, password: string) {
      try {
        const response = await axios.post(
          `${
            import.meta.env.VITE_API_BASE_URL || "http://localhost:3001"
          }/auth/login`,
          {
            email,
            password,
          }
        );

        const { token, user } = response.data;
        this.setToken(token);
        this.setUser(user);

        return { success: true };
      } catch (error: any) {
        return {
          success: false,
          message: error.response?.data?.message || "Error al iniciar sesión",
        };
      }
    },

    async register(name: string, email: string, password: string) {
      try {
        const response = await axios.post(
          `${
            import.meta.env.VITE_API_BASE_URL || "http://localhost:3001"
          }/auth/register`,
          {
            name,
            email,
            password,
          }
        );

        const { token, user } = response.data;
        this.setToken(token);
        this.setUser(user);

        return { success: true };
      } catch (error: any) {
        return {
          success: false,
          message: error.response?.data?.message || "Error al registrarse",
        };
      }
    },

    logout() {
      this.user = null;
      this.token = null;
      this.isAuthenticated = false;
      localStorage.removeItem("token");
      delete axios.defaults.headers.common["Authorization"];
    },
  },
});
