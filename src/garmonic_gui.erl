%%#!/usr/bin/env escript
%%! -smp enable
-module(garmonic_gui).
-export([main/1]).

-include_lib("wx/include/wx.hrl").

main(_Args) ->
  Wx = wx:new(),
  Xrc = wxXmlResource:get(),
  wxXmlResource:initAllHandlers(Xrc),
  %%{ok, Gui} = application:get_env(garmonic, gui),
  true = wxXmlResource:load(Xrc, "./include/garmonic.xrc"),
  Frame = wxFrame:new(),
  wxXmlResource:loadFrame(Xrc, Frame, Wx, "MainFrame"),
  wxFrame:setMinSize(Frame, { 250, 350 }),
  wxFrame:show(Frame),
  initCallbacks(Frame),
  eventLoop(Frame),
  wx:destroy().

initCallbacks(Frame) ->
  wxFrame:connect(Frame, close_window),

  TextSc = wxXmlResource:xrcctrl(Frame,
    "text_sc", wxTextCtrl),
  TextSnp = wxXmlResource:xrcctrl(Frame,
    "text_snp", wxTextCtrl),
  TextSnt = wxXmlResource:xrcctrl(Frame,
    "text_snt", wxTextCtrl),
  TextFair = wxXmlResource:xrcctrl(Frame,
    "text_fair", wxTextCtrl),
  TextFcable = wxXmlResource:xrcctrl(Frame,
    "text_fcable", wxTextCtrl),
  TextLcable = wxXmlResource:xrcctrl(Frame,
    "text_lcable", wxTextCtrl),
  TextPnom = wxXmlResource:xrcctrl(Frame,
    "text_pnom", wxTextCtrl),
  TextQnom = wxXmlResource:xrcctrl(Frame,
    "text_qnom", wxTextCtrl),
  ButtonCalculate = wxXmlResource:xrcctrl(Frame,
    "button_calculate", wxButton),

  wxButton:connect(ButtonCalculate, command_button_clicked,
    [{ callback, fun onButtonCalculateClicked/2 },
     { userData, { 
        Frame, 
        {TextSc, TextSnp, TextSnt, TextFair, TextFcable, TextLcable, TextPnom, TextQnom} 
     }}
    ]),

  wxFrame:connect(Frame, command_menu_selected,
    [{ callback, fun onMenuSelected/2 },
     { userData, Frame }]),
  ok.

onMenuSelected(Event,_) ->
    ExitId = wxXmlResource:getXRCID("ExitMenuItem"),
    HomePageId = wxXmlResource:getXRCID("HomeMenuItem"),
    AboutId = wxXmlResource:getXRCID("AboutMenuItem"),
  case Event of
    #wx{ id = ExitId, userData = Frame } ->
      wxFrame:close(Frame);
    #wx{ id = HomePageId } ->
      open_browser();
    #wx{ id = AboutId, userData = Frame } ->
      Dialog = wxMessageDialog:new(Frame,
        "Garmonic\n"
        "Copyright © 2019 Kalyta Bogdan.\n"
        "",
        [
          { caption, "Garmonic about" },
          { style, ?wxOK bor ?wxICON_INFORMATION }
        ]),
      wxDialog:showModal(Dialog),
      wxDialog:destroy(Dialog);
    _ ->
      io:format("onMenuSelected, Event = ~p~n", [Event])
  end.

onButtonCalculateClicked(#wx{ userData = { _Frame, {TextSc, TextSnp, TextSnt, TextFair, TextFcable, TextLcable, TextPnom, TextQnom}} },_) ->
    Sc = list_to_integer(wxTextCtrl:getValue(TextSc)),
    Snp = list_to_integer(wxTextCtrl:getValue(TextSnp)),
    Snt = list_to_integer(wxTextCtrl:getValue(TextSnt)),
    Fair = list_to_integer(wxTextCtrl:getValue(TextFair)),
    Fcable = list_to_integer(wxTextCtrl:getValue(TextFcable)),
    Lcable = list_to_integer(wxTextCtrl:getValue(TextLcable)),
    Pnom = list_to_integer(wxTextCtrl:getValue(TextPnom)),
    Qnom = list_to_integer(wxTextCtrl:getValue(TextQnom)),
    garmonic:calculate(Sc, Snp, Fair, Fcable, Lcable, Snt, Pnom, Qnom),
    open_browser().

eventLoop(Frame) ->
  receive
    #wx{ event = #wxClose{} } ->
        application:stop(garmonic),
        ok;
    Event ->
      io:format("eventLoop: ~p~n", [Event]),
      eventLoop(Frame)
  end.

open_browser() ->
    {ok, CurrentDirectory} = file:get_cwd(),
    wx_misc:launchDefaultBrowser(CurrentDirectory ++ "/include/home.html"),
    ok.
