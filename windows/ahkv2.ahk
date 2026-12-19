#Requires AutoHotkey v2.0+
#SingleInstance Force
#Warn
; SetTitleMatchMode 2 ; Allows partial title matching
FileEncoding("UTF-8")
SetCapsLockState("AlwaysOff")
DOTA_WINDOW := "ahk_exe dota2.exe"
NEWS_TOWER_WINDOW := "News Tower"

#HotIf WinActive(NEWS_TOWER_WINDOW)
XButton2::Right
#HotIf

SwitchLanguage() {
  Send("{Ctrl Down}{Shift Down}{Ctrl Up}{Shift Up}")
}

#HotIf WinActive(DOTA_WINDOW)
*CapsLock::
{
  Send("{Blind}{PgDn}")
  SwitchLanguage()
  KeyWait("CapsLock")
}

#HotIf !WinActive(DOTA_WINDOW)
CapsLock::SwitchLanguage()
+CapsLock::Send("{Shift Down}{Shift Up}")
^CapsLock::Send("{Ctrl Down}{Ctrl Up}")
!CapsLock::Send("{Alt Down}{Alt Up}")
#CapsLock::Send("{LWin Down}{LWin Up}")
#HotIf

; Launch Windows Terminal in quake mode if not already running.
; When WT is running, these keys pass through to WT's own globalSummon handler.
#HotIf !ProcessExist("WindowsTerminal.exe")
^vkC0::Run("wt.exe -w _quake")
!vkC0::Run("wt.exe -w _quake")
#HotIf

>!Space::
{
  Send("^!{Space}")
  KeyWait("Space")
}

; RAlt typography layer (ported from kanata; kanata dropped on Windows
; because its Interception driver prevents espanso from detecting keystrokes).
>!SC00C::SendText("—")
>!SC003::SendText("²")
>!SC004::SendText("³")
>!SC005::SendText("¼")
>!SC006::SendText("½")
>!SC007::SendText("¾")
>!SC008::SendText("¿")
>!SC009::SendText("∞")
>!SC00A::SendText("←")
>!SC00B::SendText("→")
>!SC00D::SendText("±")
; Right Alt + letter/punct — scancodes so layout (EN/RU) doesn't matter
>!SC013::SendText("®")  ; r
>!SC014::SendText("™")  ; t
>!SC019::SendText("Ø")  ; p
>!SC035::SendText("…")  ; /
>!SC023::SendText("₽")  ; h
>!SC033::SendText("«")  ; ,
>!SC034::SendText("»")  ; .
