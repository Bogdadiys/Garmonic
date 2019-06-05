-module(garmonic_sup).
-behaviour(supervisor).

-export([start_link/1]).
-export([init/1]).

start_link(Args) ->
	supervisor:start_link({local, ?MODULE}, ?MODULE, Args).

init(Args) ->
	Procs = [
        #{
            id       => garmonic_worker,
            start    => {garmonic_worker, start_link, [Args]},
            restart  => transient,
            shutdown => brutal_kill,
            type     => worker,
            modules  => [garmonic_worker]
        }
    ],
	{ok, {{one_for_one, 1, 5}, Procs}}.
