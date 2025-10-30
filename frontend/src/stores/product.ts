import { defineStore } from "pinia";
import axios from "axios";

export interface Product {
  id: string;
  name: string;
  description: string;
  price: number;
  stock: number;
  createdAt: string;
  updatedAt: string;
}

export const useProductStore = defineStore("product", {
  state: () => ({
    products: [] as Product[],
    loading: false,
    error: null as string | null,
  }),

  actions: {
    async fetchProducts() {
      this.loading = true;
      this.error = null;

      try {
        const response = await axios.get(
          `${
            import.meta.env.VITE_API_BASE_URL || "http://localhost:3001"
          }/products`
        );
        this.products = response.data;
      } catch (error: any) {
        this.error =
          error.response?.data?.message || "Error al cargar productos";
      } finally {
        this.loading = false;
      }
    },

    async createProduct(
      productData: Omit<Product, "id" | "createdAt" | "updatedAt">
    ) {
      try {
        const response = await axios.post(
          `${
            import.meta.env.VITE_API_BASE_URL || "http://localhost:3001"
          }/products`,
          productData
        );
        this.products.push(response.data);
        return { success: true };
      } catch (error: any) {
        return {
          success: false,
          message: error.response?.data?.message || "Error al crear producto",
        };
      }
    },

    async updateProduct(id: string, productData: Partial<Product>) {
      try {
        const response = await axios.put(
          `${
            import.meta.env.VITE_API_BASE_URL || "http://localhost:3001"
          }/products/${id}`,
          productData
        );
        const index = this.products.findIndex((p) => p.id === id);
        if (index !== -1) {
          this.products[index] = response.data;
        }
        return { success: true };
      } catch (error: any) {
        return {
          success: false,
          message:
            error.response?.data?.message || "Error al actualizar producto",
        };
      }
    },

    async deleteProduct(id: string) {
      try {
        await axios.delete(
          `${
            import.meta.env.VITE_API_BASE_URL || "http://localhost:3001"
          }/products/${id}`
        );
        this.products = this.products.filter((p) => p.id !== id);
        return { success: true };
      } catch (error: any) {
        return {
          success: false,
          message:
            error.response?.data?.message || "Error al eliminar producto",
        };
      }
    },
  },
});
