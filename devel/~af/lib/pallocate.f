\ $Id: devel/~af/lib/pallocate.f,v since-d2ef447 2002/06/18 14:50:22 anfilat Exp $
\ Andrey Filatkin, af@forth.org.ru
\ Work in spf3, spf4
\ Выделение динамической памяти, доступной во всех потоках

: ALLOCATE-PROCESS ( u -- a-addr ior )
  CELL+ 9 ( HEAP_ZERO_MEMORY) GetProcessHeap HeapAlloc
  DUP IF R@ OVER ! CELL+ 0 ELSE -300 THEN
;
: FREE-PROCESS ( a-addr -- ior )
  CELL- 0 GetProcessHeap HeapFree ERR
;
