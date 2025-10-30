<template>
  <div class="min-h-screen bg-gray-100">
    <!-- Header -->
    <header class="bg-white shadow">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex justify-between items-center py-6">
          <h1 class="text-3xl font-bold text-gray-900">Gestión de Productos</h1>
          <div class="flex items-center space-x-4">
            <span class="text-sm text-gray-700">{{
              authStore.user?.name
            }}</span>
            <Button
              @click="handleLogout"
              label="Cerrar Sesión"
              severity="secondary"
              outlined
            />
          </div>
        </div>
      </div>
    </header>

    <!-- Main Content -->
    <main class="max-w-7xl mx-auto py-6 sm:px-6 lg:px-8">
      <div class="px-4 py-6 sm:px-0">
        <div class="flex justify-between items-center mb-6">
          <h2 class="text-2xl font-bold text-gray-900">Productos</h2>
          <Button
            @click="showCreateDialog = true"
            label="Nuevo Producto"
            icon="pi pi-plus"
          />
        </div>

        <!-- Products Table -->
        <Card>
          <DataTable
            :value="productStore.products"
            :loading="productStore.loading"
            paginator
            :rows="10"
            class="p-datatable-sm"
          >
            <Column field="name" header="Nombre" sortable></Column>
            <Column field="description" header="Descripción"></Column>
            <Column field="price" header="Precio" sortable>
              <template #body="slotProps">
                ${{ slotProps.data.price.toFixed(2) }}
              </template>
            </Column>
            <Column field="stock" header="Stock" sortable></Column>
            <Column header="Acciones">
              <template #body="slotProps">
                <div class="flex space-x-2">
                  <Button
                    @click="editProduct(slotProps.data)"
                    icon="pi pi-pencil"
                    size="small"
                    severity="info"
                    outlined
                  />
                  <Button
                    @click="deleteProduct(slotProps.data.id)"
                    icon="pi pi-trash"
                    size="small"
                    severity="danger"
                    outlined
                  />
                </div>
              </template>
            </Column>
          </DataTable>
        </Card>
      </div>
    </main>

    <!-- Create/Edit Dialog -->
    <Dialog
      v-model:visible="showCreateDialog"
      :header="editingProduct ? 'Editar Producto' : 'Nuevo Producto'"
      :modal="true"
      class="p-fluid"
    >
      <form @submit.prevent="handleSubmit">
        <div class="field">
          <label for="name">Nombre</label>
          <InputText
            id="name"
            v-model="form.name"
            required
            placeholder="Nombre del producto"
          />
        </div>

        <div class="field">
          <label for="description">Descripción</label>
          <InputText
            id="description"
            v-model="form.description"
            required
            placeholder="Descripción del producto"
          />
        </div>

        <div class="field">
          <label for="price">Precio</label>
          <InputText
            id="price"
            v-model.number="form.price"
            type="number"
            step="0.01"
            required
            placeholder="0.00"
          />
        </div>

        <div class="field">
          <label for="stock">Stock</label>
          <InputText
            id="stock"
            v-model.number="form.stock"
            type="number"
            required
            placeholder="0"
          />
        </div>

        <div class="flex justify-end space-x-2 mt-4">
          <Button
            type="button"
            @click="closeDialog"
            label="Cancelar"
            severity="secondary"
            outlined
          />
          <Button
            type="submit"
            :loading="loading"
            :label="editingProduct ? 'Actualizar' : 'Crear'"
          />
        </div>
      </form>
    </Dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from "vue";
import { useRouter } from "vue-router";
import { useAuthStore } from "../stores/auth";
import { useProductStore, type Product } from "../stores/product";
import { useToast } from "primevue/usetoast";

const router = useRouter();
const authStore = useAuthStore();
const productStore = useProductStore();
const toast = useToast();

const showCreateDialog = ref(false);
const editingProduct = ref<Product | null>(null);
const loading = ref(false);

const form = reactive({
  name: "",
  description: "",
  price: 0,
  stock: 0,
});

onMounted(async () => {
  if (!authStore.isAuthenticated) {
    router.push("/login");
    return;
  }

  await productStore.fetchProducts();
});

const editProduct = (product: Product) => {
  editingProduct.value = product;
  form.name = product.name;
  form.description = product.description;
  form.price = product.price;
  form.stock = product.stock;
  showCreateDialog.value = true;
};

const closeDialog = () => {
  showCreateDialog.value = false;
  editingProduct.value = null;
  resetForm();
};

const resetForm = () => {
  form.name = "";
  form.description = "";
  form.price = 0;
  form.stock = 0;
};

const handleSubmit = async () => {
  loading.value = true;

  try {
    let result;

    if (editingProduct.value) {
      result = await productStore.updateProduct(editingProduct.value.id, form);
    } else {
      result = await productStore.createProduct(form);
    }

    if (result.success) {
      toast.add({
        severity: "success",
        summary: "Éxito",
        detail: editingProduct.value
          ? "Producto actualizado"
          : "Producto creado",
        life: 3000,
      });
      closeDialog();
    } else {
      toast.add({
        severity: "error",
        summary: "Error",
        detail: result.message,
        life: 3000,
      });
    }
  } catch (err) {
    toast.add({
      severity: "error",
      summary: "Error",
      detail: "Error inesperado",
      life: 3000,
    });
  } finally {
    loading.value = false;
  }
};

const deleteProduct = async (id: string) => {
  if (confirm("¿Estás seguro de que quieres eliminar este producto?")) {
    const result = await productStore.deleteProduct(id);

    if (result.success) {
      toast.add({
        severity: "success",
        summary: "Éxito",
        detail: "Producto eliminado",
        life: 3000,
      });
    } else {
      toast.add({
        severity: "error",
        summary: "Error",
        detail: result.message,
        life: 3000,
      });
    }
  }
};

const handleLogout = () => {
  authStore.logout();
  router.push("/login");
};
</script>




