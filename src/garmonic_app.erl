-module(garmonic_app).
-behaviour(application).

-export([start/2]).
-export([stop/1]).

start(_Type, Args) ->
    garmonic_sup:start_link(Args).

stop(_State) ->
    halt(),
    ok.
