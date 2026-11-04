<script lang="ts">
    let { onclick, children, ...props } = $props()
</script>

<button {onclick} {...props}>
    {@render children()}
</button>

<style>
    button{
        background-color: var(--theme-middle-background);
        padding: 8px 16px;

        outline: none;
        font-weight: bold;

        border: 4px solid var(--theme-border);
        border-radius: 8px;

        color: var(--theme-foreground);
        font-size: medium;

        transition: transform 0.15s ease;

    }
    button:hover{
        transform: scale(1.1);
        border-color: var(--theme-accent);
    }
    button:active{
        transform: scale(0.95);
    }
</style>