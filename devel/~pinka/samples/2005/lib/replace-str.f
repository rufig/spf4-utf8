\ Dec.2004
\ $Id: devel/~pinka/samples/2005/lib/replace-str.f,v since-ea22446 2005/03/25 14:19:57 ruv Exp $

REQUIRE STR@ ~ac/lib/str5.f

REQUIRE SPLIT- ~pinka/samples/2005/lib/split.f

: replace-str- ( s s-old s-new -- )
  \ заменить  s-old на s-new в строке s
  \ s-old и s-new освобождаются
  "" { s so sn ss }
  s STR@
  BEGIN ( dright' )
    so STR@ SPLIT-
  WHILE ( dright dleft )
    ss STR+
    sn STR@ ss STR+
  REPEAT ss STR+

  ss STR@  s STR!
  ss STRFREE
  so STRFREE
  sn STRFREE
;
: replace-str ( s-new s-old s -- )
  -ROT SWAP replace-str-
;
