INCLUDE Config.inc
INCLUDE Chess.inc
INCLUDE ChessDef.inc
INCLUDE ChessMacros.inc
INCLUDE ChessStructs.inc
INCLUDE BoardDef.inc
INCLUDE MoveDef.inc
INCLUDE Macros.inc
INCLUDE MoveStructs.inc

PUBLIC KingMove
EXTERN GetSquareContentMv:PROTO
EXTERN MoveProc:PROTO
EXTERN moveBoard:BOARDSTRUCT
EXTERN moveRet:MOVEMSG
.code
; @ Desc:		Determines if a king move is valid
KingMove PROC
KingMove ENDP
END