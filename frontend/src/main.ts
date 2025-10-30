import { createApp } from "vue";
import { createPinia } from "pinia";
import { createRouter, createWebHistory } from "vue-router";
import App from "./App.vue";
import PrimeVue from "primevue/config";
import ToastService from "primevue/toastservice";

// ✅ Tailwind primero
import "./style.css";

// ✅ Luego PrimeVue
import "primevue/resources/themes/lara-light-blue/theme.css";
import "primevue/resources/primevue.min.css";
import "primeicons/primeicons.css";

// ✅ Importa componentes globales (Button, InputText, etc.)
import Button from "primevue/button";
import InputText from "primevue/inputtext";
import Card from "primevue/card";
import Toast from "primevue/toast";

// ✅ Vistas
import LoginView from "./views/LoginView.vue";
import ProductsView from "./views/ProductsView.vue";

const routes = [
  { path: "/", redirect: "/login" },
  { path: "/login", component: LoginView },
  { path: "/products", component: ProductsView },
];

const router = createRouter({
  history: createWebHistory(),
  routes,
});

const app = createApp(App);
app.use(createPinia());
app.use(router);
app.use(PrimeVue);
app.use(ToastService);

// Componentes globales
app.component("Button", Button);
app.component("InputText", InputText);
app.component("Card", Card);
app.component("Toast", Toast);

app.mount("#app");
