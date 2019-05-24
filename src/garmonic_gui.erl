%%#!/usr/bin/env escript
%%! -smp enable
-module(garmonic_gui).
-export([main/1]).

%-mode(compile).
-include_lib("wx/include/wx.hrl").
-define(MENU_EXIT, 101).
-define(MENU_TUTORIAL, 102).
-define(MENU_ABOUT, 103).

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
  case Event of
    #wx{ id = ?MENU_EXIT, userData = Frame } ->
      wxFrame:close(Frame);
    #wx{ id = ?MENU_TUTORIAL } ->
      wx_misc:launchDefaultBrowser("http://eax.me/wxerlang/");
    #wx{ id = ?MENU_ABOUT, userData = Frame } ->
      Dialog = wxMessageDialog:new(Frame,
        "wxErlang example\n"
        "(c) Alex Alexeev 2012\n"
        "http://eax.me",
        [
          { caption, "wxErlang example" },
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
    garmonic:calculate(Sc, Snp, Fair, Fcable, Lcable, Snt, Pnom, Qnom).
  %Dialog = wxFileDialog:new(Frame),
  %wxDialog:showModal(Dialog),
  %FilePath = wxFileDialog:getPath(Dialog),
  %wxFileDialog:destroy(Dialog),
  %wxTextCtrl:setValue(InfileTextCtrl, FilePath).

eventLoop(Frame) ->
  receive
    #wx{ event = #wxClose{} } ->
      ok;
    Event ->
      io:format("eventLoop: ~p~n", [Event]),
      eventLoop(Frame)
  end.
