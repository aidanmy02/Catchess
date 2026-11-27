; Struct definitions
; For message loop
MSGSTRUCT STRUCT
	hWnd DWORD ?
	message DWORD ?
	wParam DWORD ?
	lParam DWORD ?
	time DWORD ?
	pt DWORD ?
	lPrivate DWORD ?
MSGSTRUCT ENDS

; For sending and receiving points from the window
POINT STRUCT
	x WORD ?
	y WORD ?
POINT ENDS

; Mirrors MOVESTRUCT used in BoardManager with Wnd relevant data
WNDMSG STRUCT
	uMsg DWORD ?
	curPt	POINT <>
	prevPt	POINT <>
	img DWORD ?
	br DWORD ?
WNDMSG ENDS

; For creating the window
; Source: http://learn.microsoft.com/en-us/windows/win32/api/winuser/ns-winuser-wndclassexa
WNDCLASSEXA STRUCT
	cbSize DWORD NULL
	style DWORD NULL
	lpfnWndProc DWORD NULL
	cbClsExtra DWORD NULL
	cbWndExtra DWORD NULL
	hInstance DWORD NULL
	hIcon DWORD NULL
	hCursor DWORD NULL
	hbrBackground DWORD NULL
	lpszMenuName DWORD NULL
	lpszClassName DWORD NULL
	hIconSm DWORD NULL
WNDCLASSEXA ENDS

; Source: https://learn.microsoft.com/en-us/windows/win32/api/windef/ns-windef-rect
RECT STRUCT
	left DWORD ?
	top DWORD ?
	right DWORD ?
	bottom DWORD ?
RECT ENDS

; Source: https://learn.microsoft.com/en-us/previous-versions/ms961291(v=msdn.10)
PAINTSTRUCT STRUCT
	hdc DWORD ?
	fErase DWORD NULL				; BOOL
	rcPaint RECT <>					; RECT STRUCT
	fRestore DWORD NULL				; BOOL, reserved
	fIncUpdate DWORD NULL			; BOOL, reserved
	rgbReserved BYTE 32 DUP(NULL)	; reserveD
PAINTSTRUCT ENDS

; For message passing
EXTERNDEF wndAdapt:WNDMSG