<script lang="ts">
    let { onclick, children, ...props} = $props();
</script>

<button {onclick} {...props}>
    {@render children()}
</button>

<style>
button{
    outline: none;
    background-color: #ffffff00;
    border: none;
    transition: transform 0.15s ease;
}

button:hover{
    transform: scale(1.1);
}
button:active{
    transform: scale(0.95);
}

</style>