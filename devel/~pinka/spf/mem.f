\ 03.Oct.2003  Ruv
\ $Id: devel/~pinka/spf/mem.f,v since-bdf0413 2004/02/06 14:20:49 ruv Exp $

USER-VALUE HEAP-ID
: HEAP-ID! TO HEAP-ID ;

WARNING @ WARNING 0!

\ 8 = HEAP_ZERO_MEMORY
\ 1 = HEAP_NO_SERIALIZE
\ 9 = HEAP_ZERO_MEMORY HEAP_NO_SERIALIZE OR
\ Таким образом, синхронизация при доступе к общему хипу
\  на совести вызывающей программы..

: ALLOCATE ( u -- a-addr ior ) \ 94 MEMORY
  CELL+ 9 ( HEAP_ZERO_MEMORY) \ THREAD-HEAP @
  HEAP-ID ?DUP 0= IF THREAD-HEAP @ THEN
  HeapAlloc
  DUP IF R@ OVER ! CELL+ 0 ELSE -300 THEN
;
: FREE ( a-addr -- ior ) \ 94 MEMORY
  CELL- 0
  HEAP-ID ?DUP 0= IF THREAD-HEAP @ THEN
  HeapFree ERR
;

: RESIZE ( a-addr1 u -- a-addr2 ior ) \ 94 MEMORY
  CELL+ SWAP CELL- 9 ( HEAP_ZERO_MEMORY) \ THREAD-HEAP @
  HEAP-ID ?DUP 0= IF THREAD-HEAP @ THEN
  HeapReAlloc
  DUP IF CELL+ 0 ELSE -300 THEN
;

WARNING !

: HEAP-GLOBAL ( -- )
  GetProcessHeap TO HEAP-ID
;
: HEAP-DEFAULT ( -- ) \ or HEAP-LOCAL  or HEAP-USER
  0 TO HEAP-ID
;
