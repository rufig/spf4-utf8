\ 26.Jul.2007
\ Поддержка экстра-ячеек hash-table и storage-id
\ (Вариант, использующий WID-EXTRA из ядра)

MODULE: WidExtraSupport

3 CELLS CONSTANT /THIS-EXTR   \ DataTypeLayout( cache-for-wid = x.cache-id x.storage-id x.reserved )

: MAKE-EXTR ( wid -- )
  ALIGN
  HERE DUP /THIS-EXTR DUP ALLOT ERASE
  ( wid a-addr[+ cache-for-wid ] )
  SWAP WID-EXTRA !
;

: WID-CACHEA ( wid -- a-addr[+ x.cache-id] )
  WID-EXTRA @
;
: WID-STORAGEA ( wid -- a-addr[+ x.storage-id] )
  WID-EXTRA @ CELL+
;

EXPORT

WARNING @  WARNING 0!

: WID-EXTRA ( wid -- a-addr[+ x.reserved] )  \ будет свободная для других расширений ячейка
  WID-EXTRA @ 2 CELLS +  \ оптимизатор тут все правильно сделает :)
;

..: AT-WORDLIST-CREATING DUP MAKE-EXTR ;..


' MAKE-EXTR ENUM-VOCS-FORTH \ фикс существующих словарей (!!!)

WARNING !

;MODULE
