CHECKMSG STRUCT
	uMsg DWORD ?
	prevCoord	BOARDCOORD	<>
	curCoord	BOARDCOORD	<>
	pc			BYTE		?	; piece that moved
	cStatus		BYTE		?	; check code
	isWhiteMv	BYTE		?	; check code
CHECKMSG ENDS