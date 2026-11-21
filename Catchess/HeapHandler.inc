PUBLIC InitHeap
PUBLIC AllocHeap
PUBLIC DeallocHeap

; Source: https://learn.microsoft.com/en-us/windows/win32/api/heapapi/nf-heapapi-heapalloc
HeapAlloc PROTO,		hHeap:DWORD,
						dwFlags:DWORD,
						dwBytes:DWORD

; Source: https://learn.microsoft.com/en-us/windows/win32/api/heapapi/nf-heapapi-heapfree
HeapFree PROTO,			hHeap:DWORD,
						dwFlags:DWORD,
						lpMem:DWORD

; Source: https://learn.microsoft.com/en-us/windows/win32/api/heapapi/nf-heapapi-heapcreate
HeapCreate PROTO,	flOptions:DWORD,
					dwInitialSize:DWORD,
					dwMaximumSize:DWORD