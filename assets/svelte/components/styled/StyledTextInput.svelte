<script lang="ts">
    let { placeholder="Placeholder", value = $bindable(""), ...props } = $props()
</script>

<input type="text" placeholder={placeholder} bind:value={value} {...props}>

<style>
    input[type="text"]{
        height: 40px;
        width: 400px;
        background-color: var(--theme-middle-background);
        outline: none;
        color: var(--theme-foreground);
        padding: 0px 8px;
        border: 4px solid var(--theme-border);
        border-radius: 16px;

        transition: transform 0.15s ease;

        font-size: medium;
    }
    input[type="text"]:hover{
          transform: scale(1.05);
    }
    input[type="text"]:focus{
        outline: 4px solid var(--theme-accent);
          transform: scale(1.05);

    }

</style>