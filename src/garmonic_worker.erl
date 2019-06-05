-module(garmonic_worker).
-behaviour(gen_server).
-author("Kalyta Bogdan").

%% API
-export([start_link/1, stop/0, run_gui/0]).

%%gen_server callbacks
-export([init/1, terminate/2]).
-export([handle_call/3, handle_cast/2, handle_info/2]).

%% Record

%% API
start_link(Args) ->
    gen_server:start_link({local, ?MODULE}, ?MODULE, Args, []).

stop() ->
    gen_server:stop(?MODULE).

run_gui() ->
    gen_server:cast(?MODULE, gui),
    ok.

%% gen_server callbacks
init(Args) ->
    State = #{
        run_args => Args
    },
    self() ! gui,
    {ok, State}.

terminate(_Reason, _State) ->
    ok.

handle_call(_Request, _From, State) ->
    {reply, ignore, State}.

handle_cast(_, State) ->
    {ok, State}.

handle_info(gui, State) ->
    Args = maps:get(run_args, State),
    garmonic_gui:main(Args),
    {noreply, State};
handle_info(_Info, State) -> 
    {noreply,State}.
