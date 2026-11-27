<template>
    <div class="chat-page">
        <div
            ref="scroller"
            class="chat-body flex-grow-1 overflow-y-auto"
            @scroll.passive="onScroll"
        >
            <div v-if="loadingOlder" class="d-flex justify-center pa-2">
                <v-progress-circular indeterminate size="20" width="2" />
            </div>

            <v-list-item
                v-for="message in messages"
                :title="message.name"
                :key="message.id"
            >
                <!-- {{ message.body }} -->
                <div class="markdown-preview" v-html="message.body" />
            </v-list-item>
        </div>

        <v-container fluid class="chat-input flex-grow-0">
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
    </div>
</template>

<script setup lang="ts">
    import { useLiveVue } from 'live_vue';
    import { type Message } from '../models/chat';
    import { nextTick, onMounted, ref, watch } from 'vue';

    const message = ref("");

    const props = defineProps<{
        messages: Message[]
    }>()

    const live = useLiveVue()

    const scroller = ref<HTMLElement | null>(null)
    const atBottom = ref(true)
    const loadingOlder = ref(false)
    const hasMoreOlder = ref(true)

    const BOTTOM_THRESHOLD = 48 // px from the bottom that still counts as "at bottom"
    const TOP_TRIGGER = 80 // px from the top that triggers loading older messages

    function scrollToBottom() {
        const el = scroller.value
        if (el) el.scrollTop = el.scrollHeight
    }

    function isAtBottom(el: HTMLElement) {
        return el.scrollHeight - el.scrollTop - el.clientHeight < BOTTOM_THRESHOLD
    }

    function onScroll(event: Event) {
        const el = event.target as HTMLElement
        atBottom.value = isAtBottom(el)
        if (el.scrollTop <= TOP_TRIGGER) {
            loadOlder()
        }
    }

    // Ask the server for a page of older messages (answers with has_more).
    function loadOlder() {
        if (loadingOlder.value || !hasMoreOlder.value) return

        loadingOlder.value = true
        live.pushEvent("load_older", {}, (reply: { has_more?: boolean }) => {
            hasMoreOlder.value = reply?.has_more ?? false
            loadingOlder.value = false
            nextTick(checkFill)
        })
    }

    // Keep loading while the list is too short to even have a scrollbar.
    function checkFill() {
        const el = scroller.value
        if (el && el.scrollHeight <= el.clientHeight + 1) {
            loadOlder()
        }
    }

    onMounted(async () => {
        await nextTick()
        scrollToBottom()
        atBottom.value = true
        checkFill()
    })

    // live_vue patches props in place, so watch the length (a mutated
    // reactive array keeps its identity, which an identity watch would miss).
    let lastCount = props.messages.length
    let lastFirstId = props.messages[0]?.id
    let lastLastId = props.messages[props.messages.length - 1]?.id

    watch(() => props.messages.length, async () => {
        const messages = props.messages
        const firstId = messages[0]?.id
        const lastId = messages[messages.length - 1]?.id
        const prepended = messages.length > lastCount && firstId !== lastFirstId
        const appended = lastId !== lastLastId

        lastCount = messages.length
        lastFirstId = firstId
        lastLastId = lastId

        const el = scroller.value
        if (!el) return

        if (prepended) {
            // flush: 'pre' means the DOM still shows the old list here,
            // so remember where we were and keep the same message on screen.
            const prevHeight = el.scrollHeight
            const prevTop = el.scrollTop
            await nextTick()
            el.scrollTop = el.scrollHeight - prevHeight + prevTop
            atBottom.value = isAtBottom(el)
            checkFill()
        } else if (appended) {
            // Follow the newest message only while already following.
            await nextTick()
            if (atBottom.value) {
                scrollToBottom()
                atBottom.value = true
            }
        }
    }, { flush: 'pre' })

    function submit() {
        if (message.value === "") return
        live.pushEvent("send_message", { body: message.value })
        message.value = ""
        // Always follow our own message, even if we had scrolled up.
        atBottom.value = true
    }

    function handleKeydown(event: KeyboardEvent) {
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
    .chat-page {
        height: 100dvh;
        display: flex;
        flex-direction: column;
    }

    .chat-body {
        min-height: 0; /* lets the scroll area shrink instead of pushing the form off screen */
    }

    .markdown-preview :global(h1),
    .markdown-preview :global(h2),
    .markdown-preview :global(h3) {
        margin-top: 0px;
        margin-bottom: 4px;
    }
</style>
