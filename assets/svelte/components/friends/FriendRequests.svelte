<script lang="ts">
    import { onMount } from "svelte";
    import IconButtons from "../styled/IconButtons.svelte";
    import CheckCircle from "../icons/CheckCircle.svelte";
    import XCircle from "../icons/XCircle.svelte";

    let { onFriendAdded }: { onFriendAdded: () => void } = $props();

    let requestList: any[] = $state([])

    const token = document.querySelector('meta[name="csrf-token"]')!.getAttribute('content')!;
    const url = "/friends/request";

    onMount(async ()=>{
        getRequests();
    });

    async function getRequests(){
        const response = await fetch(url, {
            method: "get",
            credentials: 'include',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-Token': token
            },
        })

        const result: any = await response.json()
        console.log(result)
        requestList = result["user_profiles"]
    }

    async function accept_request(friend_id: String){
        const response = await fetch(url, {
            method: "PATCH",
            credentials: 'include',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-Token': token
            },
            body: JSON.stringify({friend_id: friend_id})
        })

        const result: any = await response.json()

        if(result["status"] === "ok"){
            requestList = requestList.filter((x)=>x.id !== friend_id);
            onFriendAdded();
        }
        
    }

    async function deny_request(friend_id: String){
        const response = await fetch(url, {
            method: "DELETE",
            credentials: 'include',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-Token': token
            },
            body: JSON.stringify({friend_id: friend_id})
        });

        const result: any = await response.json()

        if(result["status"] === "ok"){
            requestList = requestList.filter((x)=>x.id !== friend_id);
        }
    }
</script>

<h2>Friend Requests</h2>

<ul>
    {#each requestList as request}
        <li id={request.id}>
            <span>{request["username"]}</span> 
            <div>
                <IconButtons onclick={()=>deny_request(request.id)}>
                    <XCircle color="red"/>
                </IconButtons>
                <IconButtons onclick={()=>accept_request(request.id)} >
                    <CheckCircle color="limegreen" />
                </IconButtons>
                
            </div>
        </li>
    {/each}
</ul>

<style scoped>
    ul{
        list-style: none;
    }
    li{
        display: flex;
        align-items: center;
        justify-content: space-between;
    }
</style>