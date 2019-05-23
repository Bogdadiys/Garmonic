-module(garmonic_app).
-behaviour(application).

-export([start/2]).
-export([stop/1]).

start(_Type, Args) ->
    garmonic_gui:main(Args),
    garmonic_sup:start_link().

stop(_State) ->
    autotester_statistic:stop(),
	ok.
