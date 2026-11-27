<template>
    <v-container
        fluid
        class="fill-height overflow-y-hidden"
    >
        <v-infinite-scroll
            fluid
            class=" fill-height overflow-y-hidden"
        >
            <v-list-item
                v-for="message in messages"
                :title="message.name"
                :key="message.id"
            >
                <!-- {{ message.body }} -->
                <div class="markdown-preview" v-html="message.body" />
            </v-list-item>
        </v-infinite-scroll>
    </v-container>
    <v-container
        class="bottom-0 left-0 right-0"
        fluid
    >
        <v-form 
            @submit.prevent="submit" 
        >
            <v-textarea
                v-model="message"
                @keydown="handleKeydown"
                auto-grow
                rows="1"
                max-rows="5"

                
            ></v-textarea>
        </v-form>
    </v-container>
</template>

<script setup lang="ts">
    import { useLiveVue } from 'live_vue';
    import { type Message } from '../models/chat';
    import { ref } from 'vue';

    const message = ref("");

    const props = defineProps<{
        messages: Message[]
    }>()

    const live = useLiveVue()

    function submit(){
        if (message.value === "") return
        live.pushEvent("send_message", {body: message.value})
        message.value = ""
    }

    function handleKeydown(event:KeyboardEvent) {
        if (event.key !== 'Enter') return 

        if (event.shiftKey) {
            // Standard behaivour
            return;
        } else {
            // Submit
            event.preventDefault();
            submit();
        }
    }
    

</script>

<style scoped>
    .markdown-preview :global(h1),
    .markdown-preview :global(h2),
    .markdown-preview :global(h3) {
        margin-top: 0px;
        margin-bottom: 4px;
    }
</style>