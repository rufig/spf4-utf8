\ $Id: devel/~af/lib/sliteral2.f,v since-ce8cbd2 2002/08/31 13:45:13 anfilat Exp $
\ Andrey Filatkin, af@forth.org.ru

REQUIRE REPLACE-WORD lib/ext/patch.f

: SLITERAL2 \ замена стандартного SLITERAL -
\ в режиме интерпретации строка переносится в
\ динамическую память. Так предсказуемей, но появляется утечка памяти.
  STATE @ IF
    ['] _SLITERAL-CODE COMPILE,
    DUP C,
    HERE SWAP DUP ALLOT MOVE 0 C,
  ELSE
    TUCK HEAP-COPY SWAP
  THEN
; IMMEDIATE
' SLITERAL2 ' SLITERAL REPLACE-WORD
