<template>
   <v-sheet
    class="h-screen d-flex justify-center align-center"
  >
    <v-card class="mx-auto px-6 pb-6" pt-8 max-width="400" width="400"
    title="Register Account">
      <v-form v-model="valid" action="" method="post">
        <v-text-field 
          name="username"
          label="Username"
          required
          :rules="nameRules"
          v-model="username"
          variant="outlined"
          class="mb-2"
        />

        <v-text-field 
          name="password"
          label="Password"
          required
          :rules="passwordRule"
          v-model="password"
          type="password"
          variant="outlined"
          class="mb-2"
        /> 

        <input 
          type="hidden" 
          name="_csrf_token" 
          :value="csrfToken ?? ''" 
        />

        <v-btn 
          type="submit" 
          block 
          color="green"
          text="Register"
        />
      </v-form>
      <v-card-actions>
        Already have an account? <a href="/account/login">Login</a>
      </v-card-actions>
    </v-card>
  </v-sheet>
</template>

<script setup lang="ts">
  import { onMounted, ref } from 'vue';
  import { nameRules, passwordRule } from '../models/validation';

  const csrfToken = ref<string | null | undefined>(null)

  const username = ref('')
  const password = ref('')
  const valid = ref(false)

  onMounted(load)

  function load(){
    csrfToken.value=document
      .querySelector('meta[name="csrf-token"]')
      ?.getAttribute('content');
    console.log(csrfToken.value)
  }
</script>