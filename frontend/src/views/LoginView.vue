<template>
  <div class="min-h-screen flex items-center justify-center bg-gray-50 py-12 px-4 sm:px-6 lg:px-8">
    <Toast />
    <div class="max-w-md w-full space-y-8">
      <div>
        <h2 class="mt-6 text-center text-3xl font-extrabold text-gray-900">Iniciar Sesión</h2>
        <p class="mt-2 text-center text-sm text-gray-600">
          O
          <button
            @click="showRegister = !showRegister"
            class="font-medium text-indigo-600 hover:text-indigo-500"
          >
            {{ showRegister ? "iniciar sesión" : "crear cuenta" }}
          </button>
        </p>
      </div>

      <Card class="p-6">
        <form @submit.prevent="handleSubmit" class="space-y-6">
          <div v-if="showRegister">
            <label for="name" class="block text-sm font-medium text-gray-700">Nombre</label>
            <InputText
              id="name"
              v-model="form.name"
              type="text"
              required
              class="mt-1 block w-full"
              placeholder="Tu nombre completo"
            />
          </div>

          <div>
            <label for="email" class="block text-sm font-medium text-gray-700">Email</label>
            <InputText
              id="email"
              v-model="form.email"
              type="email"
              required
              class="mt-1 block w-full"
              placeholder="tu@email.com"
            />
          </div>

          <div>
            <label for="password" class="block text-sm font-medium text-gray-700">Contraseña</label>
            <InputText
              id="password"
              v-model="form.password"
              type="password"
              required
              class="mt-1 block w-full"
              placeholder="Tu contraseña"
            />
          </div>

          <div v-if="error" class="text-red-600 text-sm">
            {{ error }}
          </div>

          <div>
            <Button
              type="submit"
              :loading="loading"
              class="w-full"
              :label="showRegister ? 'Registrarse' : 'Iniciar Sesión'"
            />
          </div>
        </form>
      </Card>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive } from "vue";
import { useRouter } from "vue-router";
import { useAuthStore } from "../stores/auth";
import { useToast } from "primevue/usetoast";

// ✅ Importa componentes PrimeVue cuando usas <script setup>
import Card from "primevue/card";
import InputText from "primevue/inputtext";
import Button from "primevue/button";
import Toast from "primevue/toast";

const router = useRouter();
const authStore = useAuthStore();
const toast = useToast();

const showRegister = ref(false);
const loading = ref(false);
const error = ref("");

const form = reactive({
  name: "",
  email: "",
  password: "",
});

const handleSubmit = async () => {
  loading.value = true;
  error.value = "";

  try {
    let result;

    if (showRegister.value) {
      result = await authStore.register(form.name, form.email, form.password);
    } else {
      result = await authStore.login(form.email, form.password);
    }

    if (result?.success) {
      toast.add({
        severity: "success",
        summary: "Éxito",
        detail: showRegister.value
          ? "Cuenta creada exitosamente"
          : "Sesión iniciada correctamente",
        life: 3000,
      });
      router.push("/products");
    } else {
      error.value = result?.message || "Error en la operación";
    }
  } catch (err) {
    error.value = "Error inesperado";
  } finally {
    loading.value = false;
  }
};
</script>
