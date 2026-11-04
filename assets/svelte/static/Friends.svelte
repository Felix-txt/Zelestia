<script>
    import AddFriends from "../components/friends/AddFriends.svelte";
    import FriendRequests from "../components/friends/FriendRequests.svelte";
    import FriendsList from "../components/friends/FriendsList.svelte";

    let refreshFriendsList = $state(() => {});
</script>

<div class="container">
    <h1>Friends</h1>
    <FriendsList bind:refresh={refreshFriendsList}></FriendsList>
    <AddFriends></AddFriends>
    <FriendRequests onFriendAdded={() => refreshFriendsList()} ></FriendRequests>
</div>

<style scoped>
    h1{
        color: var(--theme-foreground);
    }
</style>