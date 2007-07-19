\ $Id: devel/~ygrek/lib/debug/rtrace.f,v since-af9bdcf 2007/07/19 14:39:16 ygreks Exp $

5 VALUE R-TRACE-DEPTH

: RTRACE
   CR ." R-STACK TRACE : "
   CR
   RP@ R-TRACE-DEPTH CELLS
   OVER + SWAP DO I STACK-ADDR. DROP CELL +LOOP ;
