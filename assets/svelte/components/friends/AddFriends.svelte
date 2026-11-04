<script lang="ts">
    import StyledButton from "../styled/StyledButton.svelte";
    import StyledTextInput from "../styled/StyledTextInput.svelte";

    let value = "";
    const token = document.querySelector('meta[name="csrf-token"]')!.getAttribute('content')!;

    const url = "/friends/request"
    async function sendRequest(){

        if (value === "" || value.trim() === "") return;

        fetch(url, {
            method: "post",
            credentials: 'include',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-Token': token
            },
            body: JSON.stringify({username: value})
        }).then(response => response.json())
        .then(data => console.log(data))
        value = ""
    }
</script>


<div class="container">
    <h2>Add Friend</h2>
    <p>You can add a friend with their username.</p>
    <div>
        <StyledTextInput bind:value={value} placeholder="Username"/>
        <StyledButton onclick={sendRequest}>
            Send Friend Request
        </StyledButton>
    </div>
    
</div>

<style>
    .container{
        display: flex;
        flex-direction: column;
        color: var(--theme-foreground);
        justify-content:left;
        align-items: start;
        width: 700px;
        height: 200px;
    }
    .container div{
        gap:20px;
    }
</style>