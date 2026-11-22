INCLUDE Chess.inc
INCLUDE WndStructs.inc
INCLUDE WndDef.inc
INCLUDE BoardStructs.inc
INCLUDE BoardDef.inc
INCLUDE AdapterDef.inc

EXTERN boardBuf:BOARDMSG
EXTERN boardPass:BOARDMSG
EXTERN wndBuf:WNDMSG
EXTERN wndPass:WNDMSG
EXTERN pcImgAdapt:BYTE

.code

WndAdapter PROC
	
WndAdapter ENDP
END