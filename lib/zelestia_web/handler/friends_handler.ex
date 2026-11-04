defmodule ZelestiaWeb.FriendsHandler do
  use GenServer

  @table_name :friends

  def start_link(_opts \\ []) do
    GenServer.start_link(__MODULE__, :ok, name: __MODULE__)
  end

  @doc """
    Returns `message_id`.
  """
  def new_request(uid1, uid2) do
    GenServer.cast(__MODULE__, {:new_request, uid1, uid2})
  end

  def get_status(u_id1, u_id2) do
    match_patern =
      [
        {
          {:"$1", :"$2", :"$3", :"$4"},
          [{:==, :"$2", u_id1, },
          {:==, :"$3", u_id2, }],
          [:"$4"]
        }
      ]

      result = :ets.select(@table_name, match_patern);

      case result do
        [status] -> status
        [] -> nil
      end
  end


  # Move to user handler and rename prob?
  def get_friend_id(user_name) do
    match_patern =
      [
        {
          {:"$1", :"$2", :"$3"},
          [{:==, :"$2", user_name}],
          [:"$1"]
        }
      ]

    result = :ets.select(:users, match_patern)

    case result do
      [] -> ""
      [uid] -> uid
    end
  end

  @doc """
    Get user ids of users who has sent
    friend request to the user whos id is inputed

    Returns an array of user ids
  """
  def get_requests(user_id) do
    match_patern =
      [
        {
          {:"$1", :"$2", :"$3", :"$4"},
          [
            {:==, :"$2", user_id},
            {:==, :"$4", "pending"}
            ],
          [:"$3"]
        }
      ]

    result = :ets.select(@table_name, match_patern)

    result
  end

  def get_friends(user_id) do
    match_patern =
      [
        {
          {:"$1", :"$2", :"$3", :"$4"},
          [
            {:==, :"$2", user_id},
            {:==, :"$4", "friends"}
            ],
          [:"$3"]
        }
      ]

    result = :ets.select(@table_name, match_patern)

    result
  end

  def accept_request(uid1, uid2) do
    GenServer.cast(__MODULE__, {:accept_request, uid1, uid2, })
  end

  def deny_request(uid1, uid2) do
    GenServer.cast(__MODULE__, {:remove_friend, uid1, uid2, })
  end
  def remove_friend(uid1, uid2) do
    GenServer.cast(__MODULE__, {:remove_friend, uid1, uid2, })
  end

  def init(:ok) do
    state = :ets.new(@table_name, [:ordered_set, :protected, :named_table, read_concurrency: true])
    {:ok, state}
  end

  def handle_cast({:new_request, uid1, uid2}, state) do
    :ets.insert(@table_name, {Enum.join([uid1 , uid2]) ,uid1, uid2, "sent"})
    :ets.insert(@table_name, {Enum.join([uid2 , uid1]), uid2, uid1, "pending"})
    {:noreply, state}
  end

  def handle_cast({:accept_request, uid1, uid2}, state) do
    :ets.insert(@table_name, {Enum.join([uid1 , uid2]), uid1, uid2, "friends"})
    :ets.insert(@table_name, {Enum.join([uid2 , uid1]), uid2, uid1, "friends"})
    {:noreply, state}
  end

  def handle_cast({:remove_friend, uid1, uid2}, state) do
    IO.puts("sad")
    :ets.match_delete(@table_name, {Enum.join([uid1 , uid2]), uid1, uid2, :_})
    :ets.match_delete(@table_name, {Enum.join([uid2 , uid1]), uid2, uid1, :_})
    {:noreply, state}
  end

end
