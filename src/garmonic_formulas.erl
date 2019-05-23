-module(garmonic_formulas).
-author("Kalyta Bogdan").
%% API
%%  resistance
-export([power_line_resistance/2]).
-export([cable_resistance/3]).
-export([transformer_resistance/2]).
%%  delta power
-export([power_ad/3]).
-export([power_transformer/3]).
-export([power_power_line/3]).
%% capacitor banks
-export([capacitor_banks/3]).

-export([i/2, garmonic_sum_ad/2, voltage_garmonic/3, reactive_resistance/2]).

%%Macros
-define(RESISTIVITY, [
    {25,  1.28},
    {35,  0.91},
    {50,  0.63},
    {70,  0.43},
    {95,  0.306},
    {120, 0.25},
    {150, 0.2},
    {185, 0.17},
    {240, 0.121}
]).

-define(TRANSFORMER, [
    {  400, {  900,   5500, 0.045}},
    {  630, { 1250,   7600, 0.055}},
    { 1000, { 1900,  10500, 0.055}},
    { 1600, { 3300,  16500, 0.055}},
    { 6300, { 7400,  46500, 0.075}},
    {10000, {14000,  60000, 0.105}},
    {16000, {21000,  85000, 0.110}},
    {32000, {35000, 145000, 0.105}},
    {63000, {59000, 235000, 0.105}}
]).

-define(U_NOM, 6000).
%% API
%%  resistance
% WireGauge = 70, 95, 120, 150, 185, 240 mm^2
power_line_resistance(Garmonic, WireGauge) ->
    Resistivity = 31.5,
    R1 = Resistivity / WireGauge,
    X = 0.1 * math:sqrt(Garmonic / R1),
    {ok, K} = koef_resistance(X),
    Resistance = R1 * K,
    {ok, KoefSum} = sum_koef_resistance(R1),
    Resistance * math:sqrt(KoefSum).

% WireGauge = 25, 35, 50, 70, 95, 120, 150, 185, 240 mm^2
cable_resistance(Garmonic, WireGauge, Lenght) ->
    K = math:sqrt(Garmonic),
    Resistivity = proplists:get_value(WireGauge, ?RESISTIVITY),
    R1 = Resistivity * Lenght,
    Resistance = R1 * K,
    Resistance.

transformer_resistance(Garmonic, R1) ->
    K = 1 + 0.1 * math:pow(Garmonic, 1.2),
    Resistance = K * R1, %% R1?
    Resistance.

%%  delta power
power_ad(Garmonic, PowerNominal, Voltage) ->
    K = 6,
    Efficiency = 0.95,
    DeltaPowerNominal = PowerNominal * (1 - Efficiency) / Efficiency,
    {ok, GarmonicSum} = garmonic_sum_ad(Voltage, Garmonic),
    Power = DeltaPowerNominal * math:pow(K, 2) * GarmonicSum,
    Power.

power_transformer(Garmonic, S, Voltage) ->
    {ok, GarmonicSumTransformer} = garmonic_sum_transformer(Voltage, Garmonic),
    {ok, GarmonicSum} = garmonic_sum(Voltage, Garmonic),
    {PowerXX, PowerSc, VoltageSc} = proplists:get_value(S, ?TRANSFORMER),
    PowerXX * GarmonicSum  + 0.607 * (PowerSc / VoltageSc) * GarmonicSumTransformer.
    
power_power_line(I, R, Sum) ->
    3 * (Sum + math:pow(I, 2) * R). 
%% capacitor banks
capacitor_banks(Garmonic, Capacity, Voltage) ->
    {ok, GarmonicSum} = garmonic_sum(Voltage, Garmonic),
    Tg = 0.0045,
    Capacity *Tg * GarmonicSum.



%% internal
sum_koef_resistance(R1) ->
    sum_koef_resistance(R1, 0, 1).

sum_koef_resistance(_R1, Sum, 40) ->
    {ok, Sum};
sum_koef_resistance(R1, Sum, GarmonicNum) ->
    X = 0.1 * math:sqrt(GarmonicNum / R1),
    {ok, K} = koef_resistance(X),
    NewSum = Sum + K,
    garmonic_sum(R1, NewSum, GarmonicNum + 1).

koef_resistance(X) when X > 1 ->
    Result = X + 0.25 + (0.47 / X),
    {ok, Result};
koef_resistance(X) ->
    Result = 1 + (math:pow(X,4) / 3),
    {ok, Result}.

garmonic_sum(Voltage, Garmonic) ->
    garmonic_sum_ad(Voltage, 0, Garmonic).

garmonic_sum(_Voltage, Sum, 1) ->
    {ok, Sum};
garmonic_sum(Voltage, Sum, Garmonic) ->
    Voltage1 = ?U_NOM,
    NewSum = Sum + math:pow((Voltage / Voltage1), 2),
    garmonic_sum(Voltage, NewSum, Garmonic - 1).

garmonic_sum_ad(Voltage, Garmonic) ->
    garmonic_sum_ad(Voltage, 0, Garmonic).

garmonic_sum_ad(_Voltage, Sum, 1) ->
    {ok, Sum};
garmonic_sum_ad(Voltage, Sum, Garmonic) ->
    Voltage1 = ?U_NOM,
    NewSum = Sum + (math:pow((Voltage / Voltage1), 2) * (math:sqrt(Garmonic) + math:sqrt(Garmonic + 1)) / math:pow(Garmonic, 2)),
    garmonic_sum_ad(Voltage, NewSum, Garmonic - 1).

garmonic_sum_transformer(Voltage, Garmonic) ->
    garmonic_sum_transformer(Voltage, 0, Garmonic).

garmonic_sum_transformer(_Voltage, Sum, 1) ->
    {ok, Sum};
garmonic_sum_transformer(Voltage, Sum, Garmonic) ->
    Voltage1 = ?U_NOM,
    NewSum = Sum + math:pow((Voltage / Voltage1), 2) * ((1 + 0.005 * math:pow(Garmonic, 2))/math:sqrt(Garmonic)),
    garmonic_sum_transformer(Voltage, NewSum, Garmonic - 1).

voltage_garmonic(Garmonic, I, Sc) ->
    {ok, ReactiveResist} = reactive_resistance(Garmonic, Sc),
    Voltage = I * ReactiveResist,
    {ok, Voltage, ReactiveResist}.

i(Garmonic, Spr) ->
    Voltage = ?U_NOM /1000,
    Spr / (Garmonic * math:sqrt(3) * Voltage).

% Sc = 50..400 MBA
reactive_resistance(Garmonic, Sc) ->
    Unom = ?U_NOM,
    ReactiveResist = ((Unom * Unom) / Sc) * Garmonic,
    {ok, ReactiveResist}.
