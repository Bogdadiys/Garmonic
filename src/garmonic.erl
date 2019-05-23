-module(garmonic).
-author("Kalyta Bogdan").

%% API
-export([start/0]).
-export([calculate/8]).

%% API
start() ->
    application:ensure_all_started(?MODULE).

% garmonic:calculate(50,1000,150,150,100,1000,1000,1000).
calculate(Sc, Snp, Fair, Fcable, Lcable, Snt, Pnom, Qnom) ->
    I = i(Snp),
    Rair = r_air(Fair),
    %erlang:display(Rair),
    Rcable = r_cable({Fcable, Lcable}),
    %erlang:display(Rcable),
    %Rtr = r_tr(),
    %erlang:display(Rtr),
    {U, _Xc} = u(I, Sc),
    %erlang:display(U),
    %erlang:display(Xc),
    Pad = p_ad(U, Pnom),
    %erlang:display(Pad),
    Pt = p_t(U, Snt),
    %erlang:display(Pt),
    Pbk = p_bk(U, Qnom),
    %erlang:display(Pbk),
    Pair = p_lep(I, r_tr(Rair)),
    Pcable = p_lep(I, r_tr(Rcable)),
    %erlang:display(Pair),
    %erlang:display(Pcable),
    %% TODO make graphics
    ListPad = lists:zip(lists:seq(1,40), Pad),
    BinPad = list_to_binary(io_lib:format("~p", [[[X, Y] || {X,Y} <- ListPad]])),
    DataPad = #{
        data => binary:part(BinPad, 1, byte_size(BinPad)-2),
        title => <<"Pad">>,
        vAxis => <<"Xc">>,
        graphic => <<"Garmonics">>
    },
    {ok, ContentPad} = garmonic_dtl:render(DataPad),
    file:write_file(<<"Pad.html">>, iolist_to_binary(ContentPad)),
    ListPt = lists:zip(lists:seq(1,40), Pt),
    BinPt = list_to_binary(io_lib:format("~p", [[[X, Y] || {X,Y} <- ListPt]])),
    DataPt = #{
        data => binary:part(BinPt, 1, byte_size(BinPt)-2),
        title => <<"Pt">>,
        vAxis => <<"Xc">>,
        graphic => <<"Garmonics">>
    },
    {ok, ContentPt} = garmonic_dtl:render(DataPt),
    file:write_file(<<"Pt.html">>, iolist_to_binary(ContentPt)),
    ListPbk = lists:zip(lists:seq(1,40), Pbk),
    BinPbk = list_to_binary(io_lib:format("~p", [[[X, Y] || {X,Y} <- ListPbk]])),
    DataPbk = #{
        data => binary:part(BinPbk, 1, byte_size(BinPbk)-2),
        title => <<"Pbk">>,
        vAxis => <<"Xc">>,
        graphic => <<"Garmonics">>
    },
    {ok, ContentPbk} = garmonic_dtl:render(DataPbk),
    file:write_file(<<"Pbk.html">>, iolist_to_binary(ContentPbk)),
    ListPair = lists:zip(lists:seq(1,40), Pair),
    BinPair = list_to_binary(io_lib:format("~p", [[[X, Y] || {X,Y} <- ListPair]])),
    DataPair = #{
        data => binary:part(BinPair, 1, byte_size(BinPair)-2),
        title => <<"Pair">>,
        vAxis => <<"I">>,
        graphic => <<"Garmonics">>
    },
    {ok, ContentPair} = garmonic_dtl:render(DataPair),
    file:write_file(<<"Pair.html">>, iolist_to_binary(ContentPair)),
    ListPcable = lists:zip(lists:seq(1,40), Pcable),
    BinPcable = list_to_binary(io_lib:format("~p", [[[X, Y] || {X,Y} <- ListPcable]])),
    DataPcable = #{
        data => binary:part(BinPcable, 1, byte_size(BinPcable)-2),
        title => <<"Pcable">>,
        vAxis => <<"I">>,
        graphic => <<"Garmonics">>
    },
    {ok, ContentPcable} = garmonic_dtl:render(DataPcable),
    file:write_file(<<"Pcable.html">>, iolist_to_binary(ContentPcable)),
    ok.

%make_list(Garmonic, Pad, Pt, Pbk, Pair, Pcable) ->
%    make_list(Garmonic, Pad, Pt, Pbk, Pair, Pcable, []).
%make_list([],_,_,_,_,_,Res) ->
%    lists:reverse(Res);
%make_list([Garmonic | GarmTail], [Pad | PadTail], [Pt | PtTail], [Pbk | PbkTail], [Pair | PairTail], [Pcable | PcableTail], Res) ->
%    List = [Garmonic, Pad, Pt, Pbk, Pair, Pcable],
%    make_list(GarmTail, PadTail, PtTail, PbkTail, PairTail, PcableTail, [List | Res]).

i(Snp) ->
    i(40, Snp, []).
i(0, _, Res) ->
    Res;
i(Garmonic, Snp, Res) ->
    I = garmonic_formulas:i(Garmonic, Snp),
    i(Garmonic - 1, Snp, [I | Res]).

r_air(Fair) ->
    r_air(40, Fair, []).
r_air(0, _, Res) ->
    Res;
r_air(Garmonic, Fair, Res) ->
    R = garmonic_formulas:power_line_resistance(Garmonic, Fair),
    r_air(Garmonic - 1, Fair, [R | Res]).

r_cable({Fcable, Lcable}) ->
    r_cable(40, {Fcable, Lcable}, []).
r_cable(0, _, Res) ->
    Res;
r_cable(Garmonic, {Fcable, Lcable}, Res) ->
    R = garmonic_formulas:cable_resistance(Garmonic, Fcable, Lcable),
    r_cable(Garmonic - 1, {Fcable, Lcable}, [R | Res]).

r_tr(R) ->
    r_tr(40, lists:reverse(R), []).
r_tr(0, _R, Res) ->
    Res;
r_tr(Garmonic, [R | Tail], Res) ->
    Rtr = garmonic_formulas:transformer_resistance(Garmonic, R),
    r_tr(Garmonic - 1, Tail, [Rtr | Res]).

u(I, Sc) ->
    u(40, lists:reverse(I), Sc, [], []).
u(0, _, _, Ures, Xres) ->
    {Ures, Xres};
u(Garmonic, [I | Tail], Sc, Ures, Xres) ->
    {ok, U, X} = garmonic_formulas:voltage_garmonic(Garmonic, I, Sc),
    u(Garmonic - 1, Tail, Sc, [U | Ures], [X | Xres]).

p_ad(U, Pnom) ->
    p_ad(40, lists:reverse(U), Pnom, []).
p_ad(0, _, _, Res) ->
    Res;
p_ad(Garmonic, [U | Tail], Pnom, Res) ->
    P = garmonic_formulas:power_ad(Garmonic, Pnom, U),
    p_ad(Garmonic - 1, Tail, Pnom, [P | Res]).

p_t(U, Snt) ->
    p_t(40, lists:reverse(U), Snt, []).
p_t(0, _, _, Res) ->
    Res;
p_t(Garmonic, [U | Tail], Snt, Res) ->
    P = garmonic_formulas:power_transformer(Garmonic, Snt, U),
    p_t(Garmonic - 1, Tail, Snt, [P | Res]).

p_bk(U, Qnom) ->
    p_bk(40, lists:reverse(U), Qnom, []).
p_bk(0, _, _, Res) ->
    Res;
p_bk(Garmonic, [U | Tail], Qnom, Res) ->
    P = garmonic_formulas:capacitor_banks(Garmonic, Qnom, U),
    p_bk(Garmonic - 1, Tail, Qnom, [P | Res]).

p_lep([I | ITail], [R | RTail]) ->
    P = garmonic_formulas:power_power_line(I, R, 0),
    p_lep(2, ITail, RTail, [P]).
p_lep(41, _, _, Res) ->
    lists:reverse(Res);
p_lep(Garmonic, [I | ITail], [R | RTail], [Sum | Res]) ->
    P = garmonic_formulas:power_power_line(I, R, Sum),
    p_lep(Garmonic + 1, ITail, RTail, [P, Sum | Res]).
