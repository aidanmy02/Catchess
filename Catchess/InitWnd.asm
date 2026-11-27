INCLUDE Chess.inc
INCLUDE ChessMacros.inc
INCLUDE Config.inc
INCLUDE Error.inc
INCLUDE Wnd.inc
INCLUDE WndStructs.inc
INCLUDE WndDef.inc

PUBLIC InitWnd

EXTERN hPieceDC:DWORD
; Brush handles
EXTERN hWhiteBr:DWORD
EXTERN hBlackBr:DWORD
EXTERN hHLBr:DWORD
EXTERN hCheckHLBr:DWORD
EXTERN hCheckMateHLBr:DWORD
; Syscalls
; Source: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-adjustwindowrect
AdjustWindowRect PROTO,	lpRect:DWORD,\
						dwStyle:DWORD,\
						bMenu:DWORD				; BOOL

; Source: https://learn.microsoft.com/en-us/windows/win32/api/wingdi/nf-wingdi-createcompatibledc
;		  https://learn.microsoft.com/en-us/previous-versions/windows/embedded/ee504566(v=winembedded.60)?redirectedfrom=MSDN
CreateCompatibleDC PROTO,	hDC:DWORD

; Source: https://learn.microsoft.com/en-us/windows/win32/api/wingdi/nf-wingdi-createsolidbrush
CreateSolidBrush PROTO,	color:DWORD

; Source: https://learn.microsoft.com/en-us/windows/win32/api/libloaderapi/nf-libloaderapi-getmodulehandlea
GetModuleHandleA PROTO,	lpModuleName:DWORD

; Source: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-loadcursora
LoadCursorA PROTO,		hInstance:DWORD,\
						lpCursorName:DWORD

; Source: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-loadimagea
LoadImageA PROTO,		hInstance:DWORD,\
						lpName:DWORD,\
						uType:DWORD,\
						cxDesired:DWORD,\
						cyDesired:DWORD,\
						uFlags:DWORD

; Source: https://learn.microsoft.com/en-us/windows/win32/api/wingdi/nf-wingdi-selectobject
;		  https://learn.microsoft.com/en-us/previous-versions/windows/embedded/ee504566(v=winembedded.60)?redirectedfrom=MSDN
SelectObject PROTO,		hDC:DWORD,\
						hObject:DWORD

; Source: https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-registerclassa
RegisterClassExA PROTO,	lpWndClass:DWORD

; Source: https://learn.microsoft.com/en-us/windows/win32/api/synchapi/nf-synchapi-releasesemaphore
;		  https://learn.microsoft.com/en-us/windows/win32/sync/semaphore-objects
ReleaseSemaphore PROTO,	hSemaphore:DWORD,
						lReleaseCount:DWORD,
						lpPreviousCount:DWORD

.data
className BYTE "Catchess", 0			; class name for RegisterClassA
wndName EQU className					; window name for CreateWindowExA
wc WNDCLASSEXA <SIZEOF WNDCLASSEXA>		; WNDCLASS struct for RegisterClassA

; Piece BMP Images Paths
imgPath BYTE "Pieces\white_pawn.bmp", 0
		BYTE "Pieces\white_rook.bmp", 0
		BYTE "Pieces\white_knight.bmp", 0
		BYTE "Pieces\white_bishop.bmp", 0
		BYTE "Pieces\white_queen.bmp", 0
		BYTE "Pieces\white_king.bmp", 0
		BYTE "Pieces\black_pawn.bmp", 0
		BYTE "Pieces\black_rook.bmp", 0
		BYTE "Pieces\black_knight.bmp", 0
		BYTE "Pieces\black_bishop.bmp", 0
		BYTE "Pieces\black_queen.bmp", 0
		BYTE "Pieces\black_king.bmp", 0

.code
; @ Desc:		Initializes all necessary componenets for the window
InitWnd PROC
; @ Params:		DWORD:	eax			-	Pointer to the WndProc procedure
;				DWORD:	[esp + 8]	-	handle to semaphore
; @ Return:		VOID
	PUSH ebp
	MOV ebp, esp
	MOV wc.lpfnWndProc, eax		; Set pointer to WndProc
	CALL InitBMPs
	CALL InitBrushes

	MOV wc.style, CS_HREDRAW OR CS_VREDRAW	; Make window resizable
	CALL CreateWnd
	MOV eax, [ebp + 8]
	INVOKE ReleaseSemaphore,	eax,		; hSemaphore
								1,			; lReleaseCount
								NULL		; lpPreviousCount
	POP ebp
	RET 4
InitWnd ENDP

; @ Desc:		Registers and creates window
CreateWnd PROC
; @ Params:		NONE
; @ Return:		VOID
	PUSHAD
	INVOKE GetModuleHandleA, NULL					; lpModuleName
	checkError ERRTYPE_SYSCALL, ERR_GETHANDLE
	MOV wc.hInstance, eax							; Set hInstance from result of GetModuleHandleA

	INVOKE LoadCursorA, NULL,\						; hInstance
						IDC_ARROW					; lpCursorName
	checkError ERRTYPE_SYSCALL, ERR_LOADCURSOR
	MOV wc.hCursor, eax								; Set cursor from result of LoadCursorA

	MOV wc.lpszClassName, OFFSET className			; Set class name
	INVOKE RegisterClassExA, ADDR wc				; lpWndClass
	checkError ERRTYPE_SYSCALL, ERR_REGCLASS

	INVOKE AdjustWindowRect,	ADDR updateRect,\		; lpRect
								WS_OVERLAPPEDWINDOW,\	; dwStyle
								FALSE					; bMenu
	checkError ERRTYPE_SYSCALL, ERR_ADJRECT

	MOV eax, updateRect.right		; Use dimensions provided by AdjustWindowRect for CreateWindowExA
	SUB eax, updateRect.left		;
	MOV ebx, updateRect.bottom		;
	SUB ebx, updateRect.top			;

	INVOKE CreateWindowExA, NULL,\					; dwExStyle
							ADDR wndName,\		; lpClassName
							ADDR wndName,\			; lpWindowName
							WS_OVERLAPPEDWINDOW,\	; dwStyle
							CW_USEDEFAULT,\			; x
							CW_USEDEFAULT,\			; y
							eax,\					; nWidth
							ebx,\					; nHeight
							NULL,\					; hWndParent
							NULL,\					; hMenu
							wc.hInstance,\			; hInstance
							NULL					; lpParam
	checkError ERRTYPE_SYSCALL, ERR_CREATE
	MOV hWndMain, eax								; set hWndMain from result of CreateWindowExA

	INVOKE ShowWindow,			hWndMain,				; hWnd
								SW_SHOWDEFAULT			; nCmdShow

	POPAD
	RET
CreateWnd ENDP

; @ Desc:		Loads bitmap images of pieces
InitBMPs PROC
; @ Params:		NONE
; @ Return:		VOID
	LOCAL	hBMP:DWORD
	PUSHAD

	MOV ecx, 1
	MOV esi, OFFSET imgPath
	initBMPLoop:
		PUSHM < edi, esi, ecx>
		INVOKE CreateCompatibleDC,	NULL				; hDC
		POP ecx
		MOV hPieceDC[ecx * TYPE DWORD], eax				; Save device context for piece
		
		POP esi
		PUSH esi
		PUSH ecx
		INVOKE LoadImageA,		NULL,\							; hInst
								esi,\							; lpszName
								IMAGE_BITMAP,\					; uType
								SQR_LEN,\						; cxDesired
								SQR_LEN,\						; cyDesired
								LR_LOADFROMFILE					; fuLoad
		POP ecx

		PUSH ecx
		INVOKE SelectObject,	hPieceDC[ecx * TYPE DWORD],		; hDC
								eax								; hObject

		POPM < ecx, esi, edi >
		strScan esi, NULL
	INC ecx
	CMP ecx, NUM_IMGS
	JNZ initBMPLoop

	done:
	POPAD
	RET
InitBMPs ENDP

; @ Desc:	Creates brushes for painting in window
InitBrushes PROC
; @ Params:	NONE
; @ Return:	VOID
	INVOKE CreateSolidBrush,	COLOR_WHITE				; color
	MOV hWhiteBr, eax

	INVOKE CreateSolidBrush,	COLOR_BLACK				; color
	MOV hBlackBr, eax

	INVOKE CreateSolidBrush,	COLOR_HL
	MOV hHLBr, eax

	INVOKE CreateSolidBrush,	COLOR_CHECKHL
	MOV hCheckHLBr, eax

	INVOKE CreateSolidBrush,	COLOR_CHECKMATEHL
	MOV hCheckMateHLBr, eax

	RET
InitBrushes ENDP
END