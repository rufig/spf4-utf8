\ 03.Oct.2003 Ruv
\ 02.Aug.2004 перенес код с переопределениями в mem2.f,
\             тут оставил вариант без дополнительной ячейки для HEAP-ID
\
\ $Id: devel/~pinka/spf/mem.f,v since-bdf0413 2004/02/06 14:20:49 ruv Exp $


REQUIRE [DEFINED] lib/include/tools.f

: HEAP-ID! ( heap -- )
\ установить хип, с которым будут работать ALLOCATE/FREE
  THREAD-HEAP !
;
: HEAP-ID ( -- heap )
\ дать установленный ранее хип для ALLOCATE/FREE
  THREAD-HEAP @
;

\ ===

[DEFINED] GetProcessHeap [IF]

: HEAP-GLOBAL ( -- )
  GetProcessHeap HEAP-ID!
;

[ELSE]

: HEAP-GLOBAL ; \ for linux

[THEN]
