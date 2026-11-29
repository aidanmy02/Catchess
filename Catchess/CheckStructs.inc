CHECKMSG STRUCT
	uMsg DWORD ?
	curCoord	BOARDCOORD	<>
	prevCoord	BOARDCOORD	<>
	pc			BYTE		?	; piece that moved
	cStatus		BYTE		?	; check code
	isWhiteMv	BYTE		?	; check code
CHECKMSG ENDS