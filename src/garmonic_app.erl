-module(garmonic_app).
-behaviour(application).

-export([start/2]).
-export([stop/1]).

start(_Type, Args) ->
    garmonic_gui:main(Args),
    stop([]),
    ok.

stop(_State) ->
    halt(),
	ok.
