( base64, win-koi, urlencode и др. конвертация строк )

USER abase
USER lbase
USER nbase

CREATE ALP64 C" ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/" ",
CREATE  AB64 C" ghijklmnopqrstuvwxyz0123456789+/ABCDEFGHIJKLMNOPQRSTUVWXYZabcdef" ",

: AL64 ( n -- char )
  1+ ALP64 + C@
;
: -AL64 ( char -- n flag )
  ALP64 COUNT 0 DO OVER OVER I + C@ = IF 2DROP I UNLOOP TRUE EXIT THEN LOOP DROP FALSE
;
: AL@
  DUP nbase @ < 0=
  IF DROP 0 ELSE C@ THEN
;
: base64 ( addr u -- addr1 u1 )
  DUP 0= IF 2DROP 4 ALLOCATE THROW abase ! abase @ 0 EXIT THEN
  2DUP + nbase !
  DUP 3 /MOD SWAP DUP >R IF 1+ THEN 4 * DUP >R CELL+ ALLOCATE THROW abase ! lbase 0!
  0 ?DO
   DUP I + AL@ 65536 *
   OVER I + CHAR+ AL@ 256 * +
   OVER I + CHAR+ CHAR+ AL@ +
   64 /MOD abase @ lbase @ + 3 CHARS + ROT AL64 SWAP C!
   64 /MOD abase @ lbase @ + 2 CHARS + ROT AL64 SWAP C!
   64 /MOD abase @ lbase @ +     CHAR+ ROT AL64 SWAP C!
   AL64 abase @ lbase @ + C!
   lbase @ 4 + lbase !
  3 +LOOP
  DROP
  abase @ R>
  R@ 1 = IF 2DUP + 2 - 2 [CHAR] = FILL THEN
  R> 2 = IF 2DUP + 1 - [CHAR] = SWAP C! THEN
;
USER _db64b \ поправка на баги энкодера Outlook

: debase64_1 ( addr u -- addr1 u1 )
  DUP 0= IF 2DROP 4 ALLOCATE THROW abase ! abase @ 0 EXIT THEN
  _db64b 0!
  0 SWAP DUP 4 / 3 * CELL+ ALLOCATE THROW abase ! lbase 0! nbase 0!
  0 ?DO
    OVER I + C@ DUP [CHAR] = =
    IF DROP 0 nbase 1+! TRUE ELSE -AL64 THEN
    IF
      3 I _db64b @ - 4 MOD - 0 ?DO 64 * LOOP +
      I _db64b @ - 4 MOD 3 =
      IF abase @ lbase @ + DUP >R !
         R@ C@ R@ 2 CHARS + C@ R@ C! R> 2 CHARS + C!
         3 lbase +! 0
      THEN
    ELSE DROP _db64b 1+! THEN
  LOOP 2DROP abase @ lbase @ nbase @ - 0 MAX
;
VECT debase64 ' debase64_1 TO debase64

: +>BL ( addr u -- )
  0 ?DO DUP C@ [CHAR] + = IF BL OVER C! THEN 1+ LOOP DROP
;
(
: tHERE
  T-HERE T-BEGIN +
;
: tC,
  tHERE C! T-DP 1+!
;
: CONVERT% < addr u -- addr2 u2 >
  HEX
  2DUP +>BL
  tHERE >R >R
  BEGIN
    R@ 0 >
  WHILE
    DUP C@ [CHAR] % =
    IF R> 3 - >R
       3 + DUP 2 - 2 0 0 2SWAP >NUMBER 2DROP D>S
       DUP 0= IF DROP [CHAR] _ THEN tC,
    ELSE R> 1- >R
       DUP C@ tC, 1+
    THEN
  REPEAT DROP R> DROP

  R> tHERE OVER - OVER T-BEGIN - T-DP !
  DECIMAL
  DUP >R
  DUP CHAR+ ALLOCATE THROW DUP >R SWAP MOVE
  R> R>
;
)
: />\ ( addr u -- )
  0 ?DO DUP I + C@ [CHAR] / = IF [CHAR] \ OVER I + C! THEN LOOP DROP
;
: \>/ ( addr u -- )
  0 ?DO DUP I + C@ [CHAR] \ = IF [CHAR] / OVER I + C! THEN LOOP DROP
;
: ?=&>BL ( addr u -- )
  2DUP S"  HTTP/" SEARCH IF DROP ( 8 BL FILL) TIB - #TIB ! ELSE 2DROP THEN
  0 ?DO
    DUP I + C@ [CHAR] ? = IF BL OVER I + C! THEN
  LOOP DROP
;
: TIB>BL ( addr u -- )
  0 ?DO DUP I + C@ 9 = IF BL OVER I + C! THEN LOOP DROP
;
: TIB;>BL ( addr u -- )
  0 ?DO DUP I + C@ DUP 9 = SWAP [CHAR] ; = OR
        IF BL OVER I + C! THEN
    LOOP DROP
;
: TIB,>BL ( addr u -- )
  0 ?DO DUP I + C@ DUP [CHAR] , =
                  OVER [CHAR] ; = OR
                  OVER [CHAR] ( = OR
                  SWAP [CHAR] ) = OR
        IF BL OVER I + C! THEN
    LOOP DROP
;
: TIB,<>>BL ( addr u -- )
  0 ?DO DUP I + C@ DUP [CHAR] , =
                  OVER [CHAR] ; = OR
                  OVER [CHAR] < = OR
                  OVER [CHAR] > = OR
                  OVER [CHAR] ( = OR
                  SWAP [CHAR] ) = OR
        IF BL OVER I + C! THEN
    LOOP DROP
;
: Strip< ( addr u -- addr2 u2 )
  BEGIN
    OVER C@ 48 < >R
    OVER C@ DUP 57 > SWAP 64 < AND R> OR
  WHILE
    2 - 0 MAX SWAP 1+ SWAP
  REPEAT
;
: ..>-- ( addr u -- )
  S" .." SEARCH
  IF -4012 THROW ELSE 2DROP THEN
;
CREATE KOI HERE 0 C,
\ А       Б       В       Г       Д       Е       Ё       Ж       З       И       Й       К       Л       М       Н       О
  0xE1 C, 0xE2 C, 0xF7 C, 0xE7 C, 0xE4 C, 0xE5 C, 0xB3 C, 0xF6 C, 0xFA C, 0xE9 C, 0xEA C, 0xEB C, 0xEC C, 0xED C, 0xEE C, 0xEF C,
\ П       Р       С       Т       У       Ф       Х       Ц       Ч       Ш       Щ       Ъ       Ы       Ь       Э       Ю
  0xF0 C, 0xF2 C, 0xF3 C, 0xF4 C, 0xF5 C, 0xE6 C, 0xE8 C, 0xE3 C, 0xFE C, 0xFB C, 0xFD C, 0xFF C, 0xF9 C, 0xF8 C, 0xFC C, 0xE0 C,
\ Я       а       б       в       г       д       е       ё       ж       з       и       й       к       л       м       н
  0xF1 C, 0xC1 C, 0xC2 C, 0xD7 C, 0xC7 C, 0xC4 C, 0xC5 C, 0xA3 C, 0xD6 C, 0xDA C, 0xC9 C, 0xCA C, 0xCB C, 0xCC C, 0xCD C, 0xCE C,
\ о       п       р       с       т       у       ф       х       ц       ч       ш       щ       ъ       ы       ь       э
  0xCF C, 0xD0 C, 0xD2 C, 0xD3 C, 0xD4 C, 0xD5 C, 0xC6 C, 0xC8 C, 0xC3 C, 0xDE C, 0xDB C, 0xDD C, 0xDF C, 0xD9 C, 0xD8 C, 0xDC C,
\ ю       я
  0xC0 C, 0xD1 C,
HERE OVER 1+ - SWAP C!
CREATE WIN HERE 0 C,
\ А       Б       В       Г       Д       Е       Ё       Ж       З       И       Й       К       Л       М       Н       О
  0xC0 C, 0xC1 C, 0xC2 C, 0xC3 C, 0xC4 C, 0xC5 C, 0xA8 C, 0xC6 C, 0xC7 C, 0xC8 C, 0xC9 C, 0xCA C, 0xCB C, 0xCC C, 0xCD C, 0xCE C,
\ П       Р       С       Т       У       Ф       Х       Ц       Ч       Ш       Щ       Ъ       Ы       Ь       Э       Ю
  0xCF C, 0xD0 C, 0xD1 C, 0xD2 C, 0xD3 C, 0xD4 C, 0xD5 C, 0xD6 C, 0xD7 C, 0xD8 C, 0xD9 C, 0xDA C, 0xDB C, 0xDC C, 0xDD C, 0xDE C,
\ Я       а       б       в       г       д       е       ё       ж       з       и       й       к       л       м       н
  0xDF C, 0xE0 C, 0xE1 C, 0xE2 C, 0xE3 C, 0xE4 C, 0xE5 C, 0xB8 C, 0xE6 C, 0xE7 C, 0xE8 C, 0xE9 C, 0xEA C, 0xEB C, 0xEC C, 0xED C,
\ о       п       р       с       т       у       ф       х       ц       ч       ш       щ       ъ       ы       ь       э
  0xEE C, 0xEF C, 0xF0 C, 0xF1 C, 0xF2 C, 0xF3 C, 0xF4 C, 0xF5 C, 0xF6 C, 0xF7 C, 0xF8 C, 0xF9 C, 0xFA C, 0xFB C, 0xFC C, 0xFD C,
\ ю       я
  0xFE C, 0xFF C,
HERE OVER 1+ - SWAP C!

: CKOI>WIN ( char1 -- char2 )
  KOI COUNT 0 DO 2DUP I + C@ = IF 2DROP WIN I + 1+ C@ UNLOOP EXIT THEN LOOP DROP
;
: KOI>WIN ( addr u -- addr u )
  2DUP
  0 ?DO DUP I + C@ CKOI>WIN OVER I + C! LOOP DROP
;
: CWIN>KOI ( char1 -- char2 )
  WIN COUNT 0 DO 2DUP I + C@ = IF 2DROP KOI I + 1+ C@ UNLOOP EXIT THEN LOOP DROP
;
: WIN>KOI ( addr u -- addr u )
  2DUP
  0 ?DO DUP I + C@ CWIN>KOI OVER I + C! LOOP DROP
;
: asTib ( addr u -- )
  #TIB ! TO TIB >IN 0!
;
