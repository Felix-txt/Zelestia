defmodule ZelestiaWeb.Router do
  use ZelestiaWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {ZelestiaWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  # public
  scope "/", ZelestiaWeb do
    pipe_through :browser
    live "/svelte_demo", SvelteDemoLive

    get "/account/login", AccountController, :load_login
    get "/account/create", AccountController, :load_create

    post "/account/login", AccountController, :login
    post "/account/create", AccountController, :create
    post "/account/logout", AccountController, :logout
  end

  pipeline :auth do
    plug :bouncer
  end

  pipeline :channel? do
    plug :channel_exists?
  end

  # Must be Logged in to acces
  scope "/", ZelestiaWeb do
    pipe_through [:browser, :auth]

    get "/", PageController, :home

    get "/friends", FriendController, :get_friends
    get "/friends/request", FriendController, :get_requests
    post "/friends/request", FriendController, :new_request
    patch "/friends/request", FriendController, :accept_request
    delete "/friends/request", FriendController, :deny_request
  end

  scope "/channels/:channel_id", ZelestiaWeb do
    pipe_through [:browser, :auth, :channel?]

    live "/", Chat
  end

  # Other scopes may use custom stacks.
  # scope "/api", ZelestiaWeb do
  #   pipe_through :api
  # end

  defp bouncer(conn, _opts) do
    if :ets.lookup(:users, get_session(conn, :user_id)) != [] do
      conn
    else
      conn
      |> put_flash(:error, "Must be logged in to view this page.")
      |> redirect(to: "/account/login")
      |> halt()
    end
  end

  defp channel_exists?(conn, _opts) do

    if :ets.lookup(:channels, conn.params["channel_id"]) != [] do
      conn
    else
      conn
      |> put_flash(:error, "Channel dose not exist.")
      |> redirect(to: "/")
      |> halt()
    end
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:zelestia, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: ZelestiaWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
