\ $Id: devel/~af/lib/struct.f,v since-ce8cbd2 2002/08/31 13:45:13 anfilat Exp $
\ Andrey Filatkin, af@forth.org.ru
\ Объявление структур, содержащих элементы - функции.

: STRUCT: ( "name" -- old-current )
  VOCABULARY
  GET-CURRENT
  ALSO LATEST NAME> EXECUTE DEFINITIONS
  0
;
: ;STRUCT ( old-current -- )
  S" /SIZE" ['] CONSTANT EVALUATE-WITH
  SET-CURRENT PREVIOUS
;
: f: ( offset "new-name" -- offset+cell )
  CREATE DUP , CELL+
  DOES> @ OVER @ + @ API-CALL
;
: f...: ( offset "new-name" -- offset+cell )
  CREATE DUP , CELL+
  DOES> SWAP >R @ OVER @ + @ API-CALL
  R> 0 DO NIP LOOP
;
