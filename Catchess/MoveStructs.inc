COORD STRUCT
	x BYTE ?
	y BYTE ?
COORD ENDS

MOVEMSG STRUCT
	coord		COORD	<>
	isWhiteMv	BYTE	?		; Boolean
	isChecked	BYTE	?		; Boolean
MOVEMSG ENDS