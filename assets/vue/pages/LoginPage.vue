<template>
   <v-sheet
    class="bg-blue h-screen d-flex justify-center align-center"
  >
    <v-card class="mx-auto px-6 pb-6" pt-8 max-width="400" width="400"
    title="Login">
      <v-form v-model="valid" action="" method="post">
        <v-text-field 
          label="Username"
          required
          :rules="nameRules"
          v-model="username"
          variant="outlined"
          class="mb-2"
        >

        </v-text-field>
        <v-text-field 
          label="Password"
          required
          :rules="passwordRule"
          v-model="password"
          type="password"
          variant="outlined"
          class="mb-2"> 

        </v-text-field>
        <v-btn type="submit" block color="green">
          Login
        </v-btn>
      </v-form>
    </v-card>
  </v-sheet>
</template>

<script setup lang="ts">
  import { ref } from 'vue';

  type ValidationRule = (value: string | undefined | null) => boolean | string

  const username = ref('')
  const password = ref('')
  const valid = ref(false)

  const nameRules: ValidationRule[] = [
    (name) => {
      if(name) return true;
      return "Required"
    }
  ]

  const passwordRule: ValidationRule[] = [
    (name) => {
      if(name) return true;
      return "Required"
    }
  ]
  
  async function submit(){
    if(!valid.value) return;
    try {
      //const data = await api.login(username.value, password.value)
      //console.log(data)
      //localStorage.setItem("token", data.token)
      //router.push("/")
    } catch (error) {
      console.log((error as Error).message)
    }
  }


</script>