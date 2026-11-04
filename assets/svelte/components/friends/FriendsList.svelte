<script lang="ts">
    import { onMount } from "svelte";

    let { refresh = $bindable() }: { refresh: () => void } = $props();

    const token = document.querySelector('meta[name="csrf-token"]')!.getAttribute('content')!;
    const url = "/friends";

    let friendsList: any[] = $state([]);;
    let visibleFriendsList = $derived([...friendsList].sort((a,b)=> a["username"].localeCompare(b["username"])));
    refresh = getFriends;

    onMount(async ()=>{
        getFriends();
    });

    async function getFriends(){
        const response = await fetch(url, {
            method: "get",
            credentials: 'include',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-Token': token
            },
        })

        const result: any = await response.json()
        friendsList = result["user_profiles"]
    }
</script>

<ul>
    {#each visibleFriendsList as friendProfile}
        <li id={friendProfile["id"]}>
            <span>{friendProfile["username"]}</span>
        </li>
    {/each}
</ul>

<style scoped>

</style>