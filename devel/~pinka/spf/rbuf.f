\ 2012
\ Распределение памяти на стеке возвратов с автоматическим освобождением при выходе.
\ $Id: devel/~pinka/spf/rbuf.f,v since-bf4c488 2012/08/18 00:06:07 ruv Exp $

\ Слово RBUF ( u -- addr u ) возвращает распределеный блок памяти.
\ Память освобождается при выходе из того слова, в котором вызвано RBUF
\ Допускается запрашивать произвольное число блоков памяти.
\ Если свободного пространства недостаточно, то произойдет аппаратное исключение STACK_OVERFLOW


: (FREE-RBUF)
  R> RFREE
;
: RBUF ( u -- addr u )
  R>
  OVER CELL+ 1- >CELLS DUP RALLOT SWAP >R  ( u r a )
  ['] (FREE-RBUF) >R
  SWAP >R
  SWAP
;

\EOF

: test
    RP@ .
  12 RBUF ( addr u )
    OVER . DUP . 2DUP + . CR
    RP@ . CR
  2DUP DUMP
  2DUP ERASE
;

  test DUMP
