\ timestamp в дату
\ и наоборот
\
\ NB - Пока что некорректно работает (из-за високосных годов).

REQUIRE d01011970 ~ac/lib/win/date/unixdate.f

: Num>Date ( n -- s m h d m1 y )
   60 /MOD \ секунды
   60 /MOD \ минуты
   24 /MOD \ часы
   100 * 36525 /MOD
   >R
   100 / \ дней от начала года
   МесяцДень \ день месяц
   R> 1970 + \ год
   ;

: Date>Num ( s m h d m1 y -- n )
  >Дата d01011970 - SecsPerDay * SWAP
  3600 * + SWAP
  60 * + + ;

\ 1000000 Num>Date Date>Num .
