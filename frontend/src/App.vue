<template>
  <div id="app" class="min-h-screen bg-gray-100">
    <Toast />
    <router-view />
  </div>
</template>

<script setup lang="ts">
import { onMounted } from "vue";
import { useAuthStore } from "./stores/auth";

const authStore = useAuthStore();

onMounted(() => {
  // Verificar si hay token guardado
  const token = localStorage.getItem("token");
  if (token) {
    authStore.setToken(token);
  }
});
</script>




