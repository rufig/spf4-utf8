\ (c) 1999-2000 Юрий Жиловец
\ Избранные места (с) Андрей Черезов

S" ~yz/lib/wincons.f" INCLUDED

REQUIRE PRESS ~yz/lib/common.f
REQUIRE (| ~yz/lib/printf.f

\ -----------------------------------
\ 1.01 Элементам присвоен приятный для глаза цвет вместо стандартного
\ 1.02 Ширина строк ввода считается по размеру клетки
\ 1.03 Добавлено слово "изСписка" как совершенно необходимое
\ 1.04 Исправлена куча ошибок из всех предыдущих версий
\ 1.05 Теперь работают клавиши pgup, pgdn, ctrl+pgup, ctrl+pgdn
\ 1.06 Кажется, заработала под НТ. Благодаря SPF-INIT из 3.73 упрощено создание blank.exe

\ : DEBUG. (.") SPACE ;
\ : : : LATEST POSTPONE LITERAL POSTPONE DEBUG. ;

" Blank 1.06" ASCIIZ version

\ работа с окнами

WINAPI: RegisterClassA   USER32.DLL
WINAPI: CreateWindowExA  USER32.DLL
WINAPI: SetWindowTextA   USER32.DLL
WINAPI: UpdateWindow     USER32.DLL
WINAPI: BeginPaint       USER32.DLL
WINAPI: EndPaint         USER32.DLL
WINAPI: GetClassNameA    USER32.DLL
WINAPI: TextOutA         GDI32.DLL
WINAPI: LoadIconA        USER32.DLL
WINAPI: DefWindowProcA   USER32.DLL
WINAPI: ShowWindow       USER32.DLL
WINAPI: GetMessageA      USER32.DLL
WINAPI: DispatchMessageA USER32.DLL
WINAPI: TranslateMessage USER32.DLL
WINAPI: PostQuitMessage  USER32.DLL
WINAPI: DestroyWindow    USER32.DLL
WINAPI: GetSystemMetrics USER32.DLL
WINAPI: CreateIcon       USER32.DLL
WINAPI: DestroyIcon      USER32.DLL
WINAPI: MoveWindow       USER32.DLL
WINAPI: GetDC            USER32.DLL
WINAPI: GetTextExtentPoint32A    GDI32.DLL
WINAPI: ShowScrollBar    USER32.DLL
WINAPI: SetScrollRange   USER32.DLL
WINAPI: SetScrollPos     USER32.DLL
WINAPI: SendMessageA     USER32.DLL
WINAPI: InvalidateRgn    USER32.DLL
WINAPI: SetWindowPos     USER32.DLL
WINAPI: GetWindowRect    USER32.DLL
WINAPI: CreateFontA      GDI32.DLL
WINAPI: DialogBoxIndirectParamA USER32.DLL
WINAPI: RegisterHotKey   USER32.DLL
WINAPI: UnregisterHotKey USER32.DLL
WINAPI: LoadImageA   USER32.DLL
WINAPI: GetObjectA   GDI32.DLL
WINAPI: GetIconInfo  USER32.DLL

\ ----------------------------------------------------------------- константы
IMAGE-BASE CONSTANT HINST  \ Instance текущего приложения

      15 == win_color
       5 == edit_color

0 == keyPgUp
1 == keyPgDown
2 == keyTop
3 == keyBottom
4 == keyUp
5 == keyDown

\ ----------------------------------------------------------------- структуры
0
CELL -- MSG.hwnd
CELL -- MSG.message
CELL -- MSG.wParam
CELL -- MSG.lParam
CELL -- MSG.time
CELL -- MSG.pt
CONSTANT /MSG

\ win-структура для регистрации класса окна - WNDCLASS
0
CELL -- WNDCLASS.style
CELL -- WNDCLASS.lpfnWndProc
CELL -- WNDCLASS.cbClsExtra
CELL -- WNDCLASS.cbWndExtra
CELL -- WNDCLASS.hInstance
CELL -- WNDCLASS.hIcon
CELL -- WNDCLASS.hCursor
CELL -- WNDCLASS.hbrBackground
CELL -- WNDCLASS.lpszMenuName
CELL -- WNDCLASS.lpszClassName
CONSTANT /WNDCLASS

\ структура для регистрации форт-окна - FORTH.WNDCLASS
/WNDCLASS     ( структура FORTH.WNDCLASS включает структуру WNDCLASS )
CELL -- FORTH.WNDCLASS.link
CELL -- FORTH.WNDCLASS.wordlist
CONSTANT /FORTH.WNDCLASS

\ -------------------------------
0 VALUE hwnd
0 VALUE win-x  0 VALUE win-y  0 VALUE form-y
0 VALUE hbutt  0 VALUE winDC
\ -------------------------------------------------------------
' NOOP VALUE приЗакрытии

WINAPI: MessageBoxA      USER32.DLL
: MsgBox ( zcaption z flags -- n) ROT ROT hwnd MessageBoxA ;
: Окошко ( z --) version SWAP W: mb_Iconasterisk MsgBox DROP ;
: !! Окошко ;
: |).  |) Окошко ;   : !d  1 <| " %d" |). ;

: GETMEM ( # -- a)  ALLOCATE THROW ;
: FREEMEM ( a -- ) FREE THROW ;

USER-VALUE BUF   USER-VALUE BUF2

1024 == buf-size

: (<*)  buf-size GETMEM TO BUF  0 TO BUF2 ;
: (<**) (<*) buf-size GETMEM TO BUF2 ;

: <*    R>  BUF >R  BUF2 >R  >R (<*) ;
: <**   R>  BUF >R  BUF2 >R  >R (<**) ;

: *>
  BUF FREEMEM  BUF2 ?DUP IF FREEMEM THEN
  R>   R> TO BUF2  R> TO BUF  >R ;

\ ------------------------------------------------
WINAPI: MultiByteToWideChar  KERNEL32.DLL

: U" ( "ccc" -- ) \ ******* компиляция строки в UNICODE
  [CHAR] " PARSE
  SWAP >R PAD OVER R> 0 0 MultiByteToWideChar ( #)
  2* >R PAD HERE R@ CMOVE R> ALLOT 0 W,
;

\ ширина текущего шрифта. Работает только при созданном основном окне
: text-size ( z--w h)
  <*
  >R BUF R@ ZLEN R> winDC GetTextExtentPoint32A DROP
  BUF @ BUF CELL+ @
  *> ;
: +text-sizes ( w h w1 h1 -- w+w1 max h,h1 ) >R ROT + SWAP R> MAX ;

WINAPI: CreateDCA   GDI32.DLL
WINAPI: DeleteDC    GDI32.DLL

\ ширина шрифта по умолчанию
: text-width ( z--w)
  <*
  0 0 0 " DISPLAY" CreateDCA ( z dc)
  >R BUF SWAP DUP ZLEN ( buf z z#) SWAP R@ GetTextExtentPoint32A DROP
  BUF @ R> DeleteDC DROP
  *> ;

0 VALUE dlg-x  0 VALUE ok-x  0 VALUE before-x  0 VALUE errword-x
0 VALUE after-x  0 VALUE errmessage-x  0 VALUE template

CELL ALIGN-BYTES !

ALIGN
HERE TO template
(* ds_Center ws_Popup ws_Caption ds_Modalframe *) ,
0 ,
5  W, ( число элементов)
0 W, 0 W,
HERE TO dlg-x 100 W, 55 W,
0 W, 0 W, 0 W,
\ button ok
ALIGN
(* ws_Visible ws_Child bs_DefPushButton *) ,
0 ,
HERE TO ok-x
25 W, 32 W, 25 W, 10 W,
101 W, \ id
-1 W, 0x80 W, \ button
U"   Ok  "
0 W,
ALIGN
\ before
(* ws_Visible ws_Child *) ,
0 ,
HERE TO before-x
0 W, 3 W, 30 W, 10 W,
102 W, \ id
-1 W, 0x82 W, \ text
0 W,
0 W,
ALIGN
\ word
(* ws_Visible ws_Child *) ,
0 ,
HERE TO errword-x
30 W, 3 W, 30 W, 10 W,
100 W, \ id
-1 W, 0x82 W, \ text
0 W,
0 W,
ALIGN
\ after
(* ws_Visible ws_Child *) ,
0 ,
HERE TO after-x
60 W, 3 W, 30 W, 10 W,
103 W, \ id
-1 W, 0x82 W, \ text
0 W,
0 W,
ALIGN
\ error
(* ws_Visible ws_Child *) ,
0 ,
HERE TO errmessage-x
0 W, 15 W, 25 W, 9 W,
110 W, \ id
-1 W, 0x82 W, \ text
0 W, 0 W, 0 W,

1 ALIGN-BYTES !

WINAPI: EndDialog        USER32.DLL
WINAPI: SetTextColor     GDI32.DLL
WINAPI: GetCurrentObject GDI32.DLL
WINAPI: CreateSolidBrush GDI32.DLL
WINAPI: DeleteObject     GDI32.DLL
WINAPI: SetBkMode        GDI32.DLL
WINAPI: GetDlgCtrlID     USER32.DLL
WINAPI: SetDlgItemTextA  USER32.DLL
WINAPI: GetDialogBaseUnits USER32.DLL

0 VALUE dlg  0 VALUE rose-brush  0 VALUE hbaseunit
0 VALUE str-after  0 VALUE str-word  0 VALUE str-before
VARIABLE curstr  0 VALUE curfile

: (errwinproc)
  4 PARAMS
  ( lpar wpar msg hwnd)  TO dlg
  CASE
  W: wm_InitDialog OF
    DROP 110 dlg SetDlgItemTextA DROP
    str-before 102 dlg SetDlgItemTextA DROP
    str-word 100 dlg SetDlgItemTextA DROP
    str-after 103 dlg SetDlgItemTextA DROP
    curfile IF
      (| curfile curstr @ " Ошибка в <%s> %d" |)
    ELSE
      " Ошибка"
    THEN
    dlg SetWindowTextA DROP
    1
  ENDOF
  W: wm_Command OF 2DROP 0 dlg EndDialog DROP 1 ENDOF
  W: wm_CtlColorDlg OF 2DROP rose-brush ENDOF
  W: wm_CtlColorStatic OF >R GetDlgCtrlID
    CASE
    100 OF 0x000000FF ENDOF \ errorword
    110 OF 0x00000000 ENDOF \ errormessage
    DROP   0x00663300       \ other
    ENDCASE R@ SetTextColor DROP
    1 ( transparent) R> SetBkMode DROP
    rose-brush
  ENDOF
  DROP FALSE ENDCASE ;

' (errwinproc) WNDPROC: errwinproc

: pix>hbase  4 hbaseunit */ 1+ ;
: center-of ( x n -- xcenter) SWAP - 2/ ;
: left-of ( x n -- xleft) 2DROP 0 ;
: right-of ( x n -- xright) SWAP - ;
: screen-x  W: sm_cxFullScreen GetSystemMetrics ;
: screen-y  W: sm_cyFullScreen GetSystemMetrics ;
: scroll-width   W: sm_cxVScroll GetSystemMetrics ;

: make-strings-from-tib
\ >in можно портить, потому что error-window все равно прерывает программу
  #TIB @ >IN @ <> IF -1 ELSE 0 THEN >IN +!
  TIB >IN @ + #TIB @ >IN @ - 30 MIN str-after CZMOVE
  >IN 1-! >IN @
  BEGIN
    >IN @ 0< NOT TIB >IN @ + C@ BL <> AND
  WHILE
    >IN 1-!
  REPEAT
  TIB >IN @ + >IN @ IF 1+ THEN SWAP >IN @ - str-word CZMOVE
  >IN @ 0= IF
    str-before 0!
  ELSE
    >IN @ 1+ 30 MIN DUP TIB >IN @ + SWAP - 1+ SWAP str-before CZMOVE
  THEN ;

: error-window ( z--) >R
  132 GETMEM TO str-after  132 GETMEM TO str-before  132 GETMEM TO str-word
  CURSTR @ curstr !
  CURFILE @ IF
    CURFILE @ ZLEN 1+ GETMEM TO curfile
    CURFILE @ curfile ZMOVE
  THEN
  GetDialogBaseUnits LOWORD TO hbaseunit
  make-strings-from-tib
  R@ text-width
  str-before text-width str-word text-width str-after text-width + +
  DUP >R MAX pix>hbase 20 + dlg-x W!
  R> pix>hbase dlg-x W@ center-of before-x W!
  str-before text-width pix>hbase DUP before-x 2+ 2+ W!  before-x W@ + errword-x W!
  str-word text-width pix>hbase DUP errword-x 2+ 2+ W! errword-x W@ + after-x W!
  str-after text-width pix>hbase DUP after-x 2+ 2+ W!
  R@ text-width pix>hbase DUP errmessage-x 2+ 2+ W! dlg-x W@ center-of errmessage-x W!
  25 dlg-x W@ center-of ok-x W!
  0x00CCCCDD CreateSolidBrush TO rose-brush
  R> ['] errwinproc hwnd template HINST DialogBoxIndirectParamA DROP
  rose-brush DeleteObject DROP
  str-after FREEMEM  str-word FREEMEM  str-before FREEMEM
  BYE ;

: my-error ( ERR-NUM -> ) \ показать расшифровку ошибки
  <*
  DUP -2 = IF DROP
                ER-A @ ER-U @ BUF CZMOVE BUF error-window
           THEN
  DUP 2 <| " Ошибка #%d (0x%06X)" |) error-window
  *> ;

: error ( z--) error-window ;
: ?error ( ? z --) SWAP IF error ELSE DROP THEN ;

WORDLIST == controls-list

\ ------------------------------------------------------------- словари
WORDLIST CONSTANT CLASS-WORDLIST \ словарь (список) классов окон форта
ALSO CLASS-WORDLIST CONTEXT !

VARIABLE CURR-SAVE               \ текущий словарь компиляции на момент начала
                                 \ компиляции обработчика сообщения
VARIABLE CURRENT-CLASS           \ словарь компиляции обработчиков сообщений

: MESSAGES ( CLASS-ID -- )       \ задать новый CURRENT-CLASS
  FORTH.WNDCLASS.wordlist @ CURRENT-CLASS !
;
: SearchMsgPat
  S" 00000000MSG"   \ строка-шаблон для поиска процедуры-обработчика сообщения
;
: CreateMsgPat      \ строка-шаблон для создания процедуры-обработчика сообщения
  S" : 00000000MSG"
;
: :MSG   ( "имя_обрабатываемого_сообщения" -- )
  \ используется вместо ":" в определении процедуры обработчика сообщения
  CURRENT @ CURR-SAVE !
  CURRENT-CLASS @ CURRENT !
  BL PARSE FIND-CONSTANT2
  BASE @ >R HEX                         \ формирование процедуры с именем xxxMSG
  0 <# # # # # # # # # #>               \ где xxx - hex-код сообщения
  R> BASE !                             \ для автоматического поиска процедурой окна
  CreateMsgPat DROP 2 CHARS + SWAP MOVE
  CreateMsgPat EVALUATE
;
: ;MSG   \ завершает компиляцию процедуры-обработчика сообщения
  POSTPONE ; CURR-SAVE @ CURRENT !
; IMMEDIATE

VARIABLE ERR-MESSAGES

: FindMsgProc ( msg hwnd -- 0 | xt flag )
  >R
  BASE @ >R HEX
  0 <# # # # # # # # # #>
  R> BASE !
  SearchMsgPat DROP SWAP MOVE
  SearchMsgPat
  256 HERE R> GetClassNameA
  ?DUP IF HERE SWAP
          CLASS-WORDLIST SEARCH-WORDLIST
          IF EXECUTE FORTH.WNDCLASS.wordlist @ ELSE ERR-MESSAGES @ THEN
       ELSE ERR-MESSAGES @ THEN
  SEARCH-WORDLIST
;

: (MyWndProc)
  4 PARAMS ( lparam wparam msg hwnd )
  ALSO controls-list CONTEXT !
\  ." WNDPRC: msg=" OVER .H DUP ." hwnd=" U.
\  2SWAP OVER ." lpar=" U. DUP ." wpar=" U. CR 2SWAP CR
  2DUP \ KEY DROP
  FindMsgProc IF EXECUTE ELSE DefWindowProcA THEN ;

\ функция окна

' (MyWndProc) WNDPROC: MyWndProc

\ ---------------------------------
50 == blacklog-len

( фальшивый блок для упрощения поиска и добавления)
CREATE blacklog-begin  0 , blacklog-len ,

0
CELL -- blog.next
CELL -- blog.cnt
blacklog-len CELLS + CONSTANT /blog

: new-block ( a.next -- a.cnt)
  /blog GETMEM ( a.next new)
  DUP ROT ! ( new)
  DUP blog.next 0!  blog.cnt DUP 0! ;

: blacklog-next ( -- a.cnt)
  blacklog-begin
  BEGIN
    DUP blog.cnt @ blacklog-len <
    IF blog.cnt EXIT THEN
    blog.next DUP @ 0= IF new-block ( a.next -- a.cnt) EXIT THEN
    @
 AGAIN ;

: >blacklog ( h --)
  blacklog-next ( -- a ) DUP @ OVER 1+! 1+ CELLS + ! ;

: kill-this ( a.cnt--)
  CELL+ DUP CELL - @ CELLS OVER + SWAP
  DO
   I @ DeleteObject DROP
  CELL +LOOP ;

 : kill-them-all
  blacklog-begin blog.next @ ?DUP 0= IF EXIT THEN
  BEGIN
    ( blk) DUP blog.cnt kill-this
    blog.next @ DUP 0=
  UNTIL DROP ;

\ --------------------------- определение классов и окон --------------
VARIABLE CLASS-LINK

: Class: ( -- )
  WORDLIST
  CURRENT @ CLASS-WORDLIST CURRENT !
  >IN @  CREATE  >IN !     CURRENT !

  HERE >R  \ указатель на структуру для регистрации класса в Windows
  CLASS-LINK @               R@ FORTH.WNDCLASS.link !
  R@ FORTH.WNDCLASS.link CLASS-LINK !
  ( WORDLIST)                R@ FORTH.WNDCLASS.wordlist !

  /FORTH.WNDCLASS ALLOT
  (* CS_HREDRAW CS_VREDRAW CS_DBLCLKS CS_OWNDC *)
                             R@ WNDCLASS.style         !
  ['] MyWndProc              R@ WNDCLASS.lpfnWndProc   !
  0                          R@ WNDCLASS.cbClsExtra    !
  0                          R@ WNDCLASS.cbWndExtra    !
  HINST                      R@ WNDCLASS.hInstance     !
  0                          R@ WNDCLASS.hIcon         !
  0                          R@ WNDCLASS.hCursor       !
  win_color 1+               R@ WNDCLASS.hbrBackground !
  0                          R@ WNDCLASS.lpszMenuName  !
  HERE                       R> WNDCLASS.lpszClassName !
  BL WORD COUNT HERE SWAP DUP ALLOT MOVE 0 C,
;

: RegisterClass- ( class-id -- )
  1 HINST LoadIconA DUP >blacklog OVER WNDCLASS.hIcon !
  RegisterClassA 0= " Не могу зарегистрировать класс окна" ?error ;

\ первые четыре поля должны идти именно в таком порядке - из-за "ненастоящих" слов
0
CELL -- c.value
CELL -- c.type
CELL -- c.id
CELL -- c.hwnd
CELL -- c.x
CELL -- c.y
CELL -- c.w
CELL -- c.h
CONSTANT /control

: .controls
  controls-list @
  BEGIN
    ?DUP 0<>
  WHILE
    DUP ID. DUP NAME> >BODY /control DUMP CR CDR
  REPEAT ;

: find-control ( id -- pfa)
  >R
  controls-list @
  BEGIN
    ?DUP 0<>
  WHILE
    DUP
    NAME> >BODY c.id @ R@ =
      IF NAME> >BODY R> DROP EXIT THEN
    CDR
  REPEAT
  (| R> " find-control: Объект #%x не найден" |) error ;

VARIABLE scroll-pos  0 VALUE max-scroll  0 VALUE true-max-scroll
0 VALUE pixel/pos  0 VALUE pos/window

: move-windows ( -pixels --) <* BUF !
  controls-list @
  BEGIN
    ?DUP 0<>
  WHILE
    DUP NAME> >BODY >R ( a)
    R@ c.type @ CELL" ----" <> IF
      0 R@ c.h @ R@ c.w @ R@ c.y @ BUF @ + R@ c.x @ R@ c.hwnd @ MoveWindow DROP
    THEN
    R> DROP
    CDR
  REPEAT *> ;

: scroll-to ( pos --)
  0 MAX max-scroll MIN
  DUP scroll-pos @ = IF DROP EXIT THEN
  DUP scroll-pos !  pixel/pos * NEGATE move-windows
  1 scroll-pos @ W: sb_vert hwnd SetScrollPos DROP
  1 ( erase) 0 hwnd InvalidateRgn DROP ;

\ --------------------------- обработка сообщений ---------------------

Class: MSGWORDLIST
MSGWORDLIST FORTH.WNDCLASS.wordlist @ ERR-MESSAGES !

Class: BLANKAPP

MSGWORDLIST MESSAGES

:MSG wm_Paint
     >R 2DROP DROP
     HERE R@ BeginPaint >R
     S" Класс окна неизвестен!" SWAP 10 10 R> TextOutA DROP
     HERE R> EndPaint DROP 0
;MSG

BLANKAPP MESSAGES  \ lparam wparam msg hwnd

WINAPI: GetSysColorBrush  USER32.DLL
WINAPI: GetSysColor       USER32.DLL
WINAPI: SetBkColor        GDI32.DLL

:MSG wm_CtlColorStatic
    2DROP >R DROP
    win_color GetSysColor R> SetBkColor DROP
    win_color GetSysColorBrush
;MSG

:MSG wm_CtlColorEdit
    2DROP >R DROP
    1 ( transparent) R> SetBkMode DROP
    edit_color GetSysColorBrush
;MSG

:MSG wm_CtlColorListBox
    2DROP >R DROP
    1 ( transparent) R> SetBkMode DROP
    edit_color GetSysColorBrush
;MSG

:MSG wm_Command
  2DROP PRESS ( lpar) DUP LOWORD find-control ( pfa) >R
  HIWORD CASE

  W: bn_Clicked OF
    R@ c.type @ CASE
    CELL" butt" OF R@ c.value @ EXECUTE ENDOF
    CELL" cbox" OF R@ c.value @ 0= R@ c.value ! ENDOF
    CELL" radi" OF
      R@ c.value @ DUP c.hwnd @ R@ c.id @ SWAP - ( a n) SWAP c.value !
    ENDOF
    DROP ENDCASE
  ENDOF

  W: en_Change OF
    R@ c.type @ CELL" edit" = IF
      R@ /control + 100 W: wm_GetText R@ c.hwnd @ SendMessageA DROP
    THEN
  ENDOF

  W: cbn_SelChange OF
    R@ c.type @ CELL" list" = IF
      0 0 W: cb_GetCurSel R@ c.hwnd @ SendMessageA  R@ c.value !
    THEN
  ENDOF

  DROP ENDCASE R> DROP
  0
;MSG

:MSG wm_VScroll
  2DROP PRESS
  DUP LOWORD CASE
  W: sb_Top OF 0 scroll-to ENDOF
  W: sb_Bottom OF max-scroll scroll-to ENDOF
  W: sb_LineUp OF scroll-pos @ 1- scroll-to ENDOF
  W: sb_LineDown OF scroll-pos @ 1+ scroll-to ENDOF
  W: sb_PageUp OF scroll-pos @ pos/window - scroll-to ENDOF
  W: sb_PageDown OF scroll-pos @ pos/window + scroll-to ENDOF
  W: sb_ThumbPosition OF DUP HIWORD scroll-to ENDOF
  DROP ENDCASE
  DROP ( npos)
  0
;MSG

:MSG wm_HotKey
  2DROP PRESS
  CASE
   keyPgUp   OF scroll-pos @ pos/window - scroll-to ENDOF
   keyPgDown OF scroll-pos @ pos/window + scroll-to ENDOF
   keyTop    OF 0 scroll-to ENDOF
   keyBottom OF max-scroll scroll-to ENDOF
   keyUp     OF scroll-pos @ 1- scroll-to ENDOF
   keyDown   OF scroll-pos @ 1+ scroll-to ENDOF
  DROP
  ENDCASE
  0
;MSG

:MSG wm_Destroy
  2DROP 2DROP
  приЗакрытии EXECUTE
  kill-them-all
  keyPgUp   hwnd UnregisterHotKey DROP
  keyPgDown hwnd UnregisterHotKey DROP
  keyTop    hwnd UnregisterHotKey DROP
  keyBottom hwnd UnregisterHotKey DROP
  keyUp     hwnd UnregisterHotKey DROP
  keyDown   hwnd UnregisterHotKey DROP
  0 PostQuitMessage DROP
  0
;MSG

: CreateBlankWindow ( width height -- hwnd )
  >R >R
  0                   \ address of window create data
  HINST               \ handle of application instance
  0                   \ handle of menu, or child-window identifier
  0                   \ handle of parent or owner window
  R> screen-x MIN DUP TO win-x R> screen-y MIN DUP TO win-y SWAP 2DUP
  screen-x center-of SWAP
  screen-y center-of SWAP
  \ window style
  (* ws_Overlapped ws_SysMenu ws_Minimizebox ws_Vscroll ws_Caption *)
  BLANKAPP ( class-id ) WNDCLASS.lpszClassName @  DUP \ address of window name
                                                \ address of registered class name
  0 \ extended window style
  CreateWindowExA DUP 0= " Не могу создать окно" ?error ;

\ ---------------------------------------------------------------------

CREATE MSG1 /MSG ALLOT

: MessageLoop
  BEGIN
    0 0 0 MSG1 GetMessageA
  WHILE
    MSG1 TranslateMessage DROP
    MSG1 DispatchMessageA DROP
  REPEAT
  BYE
;

\ -----------------------------------

20 == top-border  20 == bottom-border  20 == left-border  25 == right-border

30 == row-height

VARIABLE xx  VARIABLE yy   VARIABLE ?align  ?align 0!
0 VALUE part-width  VARIABLE in-row-left   VARIABLE places-left
VARIABLE %value  %value 0!   0 VALUE row-width
\ -----------------------------------
VARIABLE next-id  100 next-id !
: id-pat  S" CREATE id000" ;
: id ( -- n) next-id @  next-id 1+! ;
: auto-create  next-id @ S>D
  <# # # # #>
  id-pat DROP 9 CHARS + SWAP MOVE
  id-pat EVALUATE ;

: place-begin
  %value @ IF
    row-width %value @ 100 */ DUP
    in-row-left @ > IF
      DROP in-row-left @ 100 row-width */ 1 <| " Осталось только %d%%" |) error
    THEN
    TO part-width
  ELSE
    places-left @ 1 < " Свободных клеток в этом ряду уже нет" ?error
    in-row-left @ places-left @ / TO part-width
  THEN ;
: place-end
  part-width xx +!  part-width in-row-left -!  places-left 1-!   %value 0! ;

: where-x ( w -- x)
  part-width
  ?align @ CASE
  0 OF left-of ENDOF
  1 OF center-of ENDOF
  2 OF right-of ENDOF
  1 <| " where: ?align=%d" |) error
  ENDCASE ?align 0!
  xx @ + left-border + ;
: where-y  ( h -- y) row-height center-of yy @ + ;
: where ( w h -- x y)
  SWAP where-x SWAP where-y ;
: where-top ( w h -- x y)
  DROP where-x yy @ ;

: percent ( n % -- n) 100 */ ;
: button-size ( z--w h) text-size 140 percent SWAP 150 percent SWAP ;
: cbox-size ( z--w h) text-size 110 percent SWAP 20 + SWAP ;

: закрыть-окно
  hwnd DestroyWindow DROP BYE ;

VARIABLE ws-group-flag   VARIABLE our-group
: ?ws-group
  ws-group-flag @ IF ws-group-flag OFF W: ws_Group ELSE 0 THEN ;

VARIABLE ptr  VARIABLE (cnt)  VARIABLE max-tx   VARIABLE max-ty  VARIABLE cnt-z
: (>ptr) ( c--) ptr @ C! ptr 1+! ;
: (copy-z) ( z -- z/0)
  HERE ptr !  (cnt) 0!
  BEGIN
    DUP C@ DUP DUP 0= SWAP [CHAR] | = OR NOT
  WHILE ( a c)
    (>ptr) 1+  (cnt) 1+!
  REPEAT 0 (>ptr)
  HERE text-size max-ty @ MAX max-ty !  max-tx @ MAX max-tx !
  ( a c) IF 1+ ELSE DROP 0 THEN ;
: add-to-list ( z wnd -- z/0) >R
  (copy-z) HERE 0 W: cb_AddString R> SendMessageA DROP ;

: mainwindow-size ( -- x y) <*
  BUF hwnd GetWindowRect DROP
  BUF 2 CELLS + @ BUF @ - 1+  BUF 3 CELLS + @ BUF CELL+ @ - 1+
  *> ;

: init-scrolling
  row-height 4 5 */ TO pixel/pos
  win-y pixel/pos / 3 - TO pos/window
  form-y pixel/pos /MOD SWAP IF 1+ THEN TO true-max-scroll ( число рядов в форме)
  true-max-scroll pos/window - TO max-scroll
  0 max-scroll 0 W: sb_vert hwnd SetScrollRange
  scroll-pos 0!
  \ расширяем окно на величину полоски
  (* swp_noMove swp_noZOrder *) mainwindow-size SWAP scroll-width +
  0 0 0 hwnd SetWindowPos DROP ;

WINAPI: SelectObject   GDI32.DLL

VARIABLE (Обычный)
VARIABLE (курсивный) VARIABLE (подчеркнутый) VARIABLE (жирный)
(курсивный) 0! (подчеркнутый) 0! (жирный) 0!

: current-font ( -- font) W: obj_Font winDC GetCurrentObject ;
: set-current-font ( font--) winDC SelectObject DROP ;
: set-font ( hwnd--) >R 1 current-font W: wm_SetFont R> SendMessageA DROP ;

: Обычный  (Обычный) @ set-current-font ;
: курсивный  -1 (курсивный) ! ;
: жирный  -1 (жирный) ! ;
: подчеркнутый  -1 (подчеркнутый) ! ;

: Шрифт ( z n --; ->bl) CREATE
  >R 0 ( defpitch, ff_dontcare) 0 ( def_quality) 0 ( clip_def_prec)
  0 ( out_def_prec) 0 ( ansi_charset) 0 (подчеркнутый) @ NEGATE
  (курсивный) @ NEGATE (жирный) @ IF 700 ( bold) ELSE 400 ( normal) THEN
  0 0 0 R> CreateFontA DUP 0= " Не могу создать шрифт" ?error
  DUP >blacklog ,
  (курсивный) 0! (подчеркнутый) 0! (жирный) 0!
  DOES> @ set-current-font ;

: load-picture ( z type -- himage)
  >R DUP 100 < IF 0 ELSE W: lr_loadfromfile THEN SWAP >R
  0 0 2R> ( type z)
  DUP 100 < IF OVER W: image_Bitmap = IF 32734 ELSE 32512 THEN + THEN
  0 LoadImageA
  ?DUP 0= " Не могу загрузить графический файл" ?error
  DUP >blacklog ;

: bitmap-size ( h -- w h)
  <*
  BUF 100 ROT GetObjectA 0= " bitmap-size: ошибка вызова GetObject" ?error
  BUF CELL+ @ BUF 2 CELLS+ @
  *> ;

: icon-size ( h -- w h)
  <*
  BUF SWAP GetIconInfo 0= " icon-size: ошибка GetIconInfo" ?error
  BUF 4 CELLS+ @ BUF 3 CELLS+ @ ( hc hm) DeleteObject DROP
  DUP bitmap-size ROT DeleteObject DROP
  *> ;

\ -----------------------------------

: Форма ( width height z -- )
  >R
  BLANKAPP RegisterClass-
  CreateBlankWindow TO hwnd
  R> hwnd SetWindowTextA DROP
  hwnd GetDC TO winDC
  top-border row-height - yy !
  current-font (Обычный) !
  controls-list SET-CURRENT
  ALSO controls-list CONTEXT ! ;

: Конец-формы
  FORTH-WORDLIST SET-CURRENT
  yy @ row-height + bottom-border + TO form-y
  form-y win-y > NOT IF
    0 W: sb_Vert hwnd ShowScrollBar
  ELSE
    init-scrolling
    0x21 0 keyPgUp   hwnd RegisterHotKey DROP
    0x22 0 keyPgDown hwnd RegisterHotKey DROP
    0x26 0 keyUp     hwnd RegisterHotKey DROP
    0x28 0 keyDown   hwnd RegisterHotKey DROP
    0x21 W: mod_Control keyTop    hwnd RegisterHotKey DROP
    0x22 W: mod_Control keyBottom hwnd RegisterHotKey DROP
  THEN
  hwnd UpdateWindow DROP
  W: sw_Show hwnd ShowWindow DROP
  MessageLoop ;

: Обработчики
  FORTH-WORDLIST SET-CURRENT ;

: (===)  ( n--) places-left ! xx 0!
  win-x left-border - right-border - DUP TO row-width in-row-left ! ;

: === ( n--) (===) row-height yy +! ;
: --- ( n--) (===) row-height 7 10 */ yy +! ;

: пусто  place-begin place-end ;

: Надпись ( z--) place-begin
  DUP >R auto-create HERE >R /control ALLOT
  ( z) text-size ( w h) 2DUP R@ c.h ! R@ c.w !
  where R@ c.y ! R@ c.x !
  0 HINST id DUP R@ c.id ! hwnd R@ c.h @ R@ c.w @ R@ c.y @ R@ c.x @
  (* ws_Child ws_Visible ss_Simple ss_NoPrefix *)
  R> R> SWAP >R " STATIC" 0
  CreateWindowExA DUP 0= " Не могу создать надпись" ?error
  DUP R@ c.hwnd ! set-font
  CELL" stat" R> c.type !
  place-end ;

: Рисунок ( z--) place-begin
  auto-create HERE >R /control ALLOT
  ( z) W: image_Bitmap load-picture DUP bitmap-size ( w h) 2DUP R@ c.h ! R@ c.w !
  where-top R@ c.y ! R@ c.x !
  0 HINST id DUP R@ c.id ! hwnd R@ c.h @ R@ c.w @ R@ c.y @ R@ c.x @
  (* ws_Child ws_Visible ss_Bitmap *)
  0 " STATIC" 0
  CreateWindowExA DUP 0= " Не могу создать рисунок" ?error
  R@ c.hwnd !
  ( hpic) W: image_Bitmap W: stm_Setimage R@ c.hwnd @ SendMessageA DROP
  CELL" stat" R> c.type !
  place-end ;

: Иконка ( z--) place-begin
  auto-create HERE >R /control ALLOT
  ( z) W: image_Icon load-picture DUP icon-size ( w h) 2DUP R@ c.h ! R@ c.w !
  where-top R@ c.y ! R@ c.x !
  0 HINST id DUP R@ c.id ! hwnd R@ c.h @ R@ c.w @ R@ c.y @ R@ c.x @
  (* ws_Child ws_Visible ss_Icon *)
  0 " STATIC" 0
  CreateWindowExA DUP 0= " Не могу создать иконку" ?error
  R@ c.hwnd !
  ( hicon) W: image_Icon W: stm_Setimage R@ c.hwnd @ SendMessageA DROP
  CELL" stat" R> c.type !
  place-end ;

: Кнопка ( z--) place-begin
  DUP >R CREATE HERE >R /control ALLOT
  ( z) button-size ( w h) 2DUP R@ c.h ! R@ c.w !
  where R@ c.y ! R@ c.x !
  0 HINST id DUP R@ c.id ! hwnd R@ c.h @ R@ c.w @ R@ c.y @ R@ c.x @
  (* ws_Child ws_Visible *)
  R> R> SWAP >R " BUTTON" 0
  CreateWindowExA DUP 0= " Не могу создать кнопку" ?error
  DUP R@ c.hwnd ! set-font
  ['] NOOP R@ c.value !
  CELL" butt" R> c.type !
  place-end ;

: Кнопка-рисунок ( z--) place-begin
  CREATE HERE >R /control ALLOT
  ( z) W: image_Bitmap load-picture DUP bitmap-size ( w h) 2DUP R@ c.h ! R@ c.w !
  where-top R@ c.y ! R@ c.x !
  0 HINST id DUP R@ c.id ! hwnd R@ c.h @ R@ c.w @ R@ c.y @ R@ c.x @
  (* ws_Child ws_Visible bs_bitmap *)
  0 " BUTTON" 0
  CreateWindowExA DUP 0= " Не могу создать кнопку-рисунок" ?error
  R@ c.hwnd !
  ( hicon) W: image_Bitmap W: bm_Setimage R@ c.hwnd @ SendMessageA DROP
  ['] NOOP R@ c.value !
  CELL" butt" R> c.type !
  place-end ;

: Кнопка-иконка ( z--) place-begin
  CREATE HERE >R /control ALLOT
  ( z) W: image_Icon load-picture DUP icon-size ( w h) 2DUP R@ c.h ! R@ c.w !
  where-top R@ c.y ! R@ c.x !
  0 HINST id DUP R@ c.id ! hwnd R@ c.h @ R@ c.w @ R@ c.y @ R@ c.x @
  (* ws_Child ws_Visible bs_icon *)
  0 " BUTTON" 0
  CreateWindowExA DUP 0= " Не могу создать кнопку-иконку" ?error
  R@ c.hwnd !
  ( hicon) W: image_Icon W: bm_Setimage R@ c.hwnd @ SendMessageA DROP
  ['] NOOP R@ c.value !
  CELL" butt" R> c.type !
  place-end ;

: дляКнопки ( xt--; ->butt) BL PARSE controls-list SEARCH-WORDLIST
  0= " Нет такой кнопки" ?error >BODY c.value ! ;

: Линия ( --) place-begin
  auto-create HERE >R /control ALLOT
  part-width 2 ( w h) 2DUP R@ c.h ! R@ c.w !
  where R@ c.y ! R@ c.x !
  0 HINST id DUP R@ c.id ! hwnd R@ c.h @ R@ c.w @ R@ c.y @ R@ c.x @
  (* ws_Child ws_Visible ss_BlackRect *)
  " line" " STATIC" 0
  CreateWindowExA DUP 0= " Не могу создать линию" ?error
  R@ c.hwnd !
  CELL" line" R> c.type !
  place-end ;

: Квадратик ( z--) place-begin
  DUP >R CREATE HERE >R /control ALLOT
  ( z) cbox-size ( w h) 2DUP R@ c.h ! R@ c.w !
  where R@ c.y ! R@ c.x !
  0 HINST id DUP R@ c.id ! hwnd R@ c.h @ R@ c.w @ R@ c.y @ R@ c.x @
  (* ws_Child ws_Visible bs_autocheckbox *)
  R> R> SWAP >R " BUTTON" 0
  CreateWindowExA DUP 0= " Не могу создать квадратик" ?error
  DUP R@ c.hwnd ! set-font
  0 R@ c.value !
  CELL" cbox" R> c.type !
  place-end
  DOES> @ ;

\ CELL -- c.value
\ CELL -- c.type  \ ---- не обрабатывать
\ CELL -- c.id    \ фальшивый - 0
\ CELL -- c.hwnd  \ здесь хранится id первой кнопки группы
: Группа  CREATE HERE >R 4 CELLS ALLOT
  -1 R@ c.value !  R@ c.id 0!  next-id @ R@ c.hwnd !
  CELL" ----" R> c.type ! ( ненастоящее окно)
  ws-group-flag ON  LATEST NAME> >BODY our-group !
  DOES> @ ;

: Кружок ( z--) place-begin
  DUP >R auto-create HERE >R /control ALLOT
  ( z) cbox-size ( w h) 2DUP R@ c.h ! R@ c.w !
  where R@ c.y ! R@ c.x !
  0 HINST id DUP R@ c.id ! hwnd R@ c.h @ R@ c.w @ R@ c.y @ R@ c.x @
  (* ws_Child ws_Visible ws_TabStop bs_autoradiobutton *) ?ws-group OR
  R> R> SWAP >R " BUTTON" 0
  CreateWindowExA DUP 0= " Не могу создать кружок" ?error
  DUP R@ c.hwnd ! set-font
  our-group @ R@ c.value !
  CELL" radi" R> c.type !
  place-end ;

: Ввод ( n --) place-begin
  DUP >R CREATE HERE >R /control ALLOT
  ( n) 1+ ALLOT part-width 1- " А" text-size ( w h) PRESS 5 +
  2DUP R@ c.h ! R@ c.w !  where R@ c.y ! R@ c.x !
  0 HINST id DUP R@ c.id ! hwnd R@ c.h @ R@ c.w @ R@ c.y @ R@ c.x @
  (* ws_Child ws_Visible ws_Border ws_TabStop es_Left es_AutoHScroll *)
  "" " EDIT" 0
  CreateWindowExA DUP 0= " Не могу создать поле ввода" ?error
  R@ c.hwnd ! \ set-font
  R@ /control + DUP 0!  R@ c.value !
  CELL" edit" R@ c.type !
  R> c.hwnd @ R> ( hwnd n)
  0 SWAP ROT W: em_LimitText SWAP SendMessageA
  place-end
  DOES> @ ;

: Ввод-числа ( n --) place-begin
  DUP >R CREATE HERE >R /control ALLOT
  ( n) 1+ ALLOT part-width " A" text-size ( w h) PRESS 5 +
  2DUP R@ c.h ! R@ c.w !  where R@ c.y ! R@ c.x !
  0 HINST id DUP R@ c.id ! hwnd R@ c.h @ R@ c.w @ R@ c.y @ R@ c.x @
  (* ws_Child ws_Visible ws_Border es_Left es_AutoHScroll es_Number *)
  "" " EDIT" 0
  CreateWindowExA DUP 0= " Не могу создать поле ввода" ?error
  R@ c.hwnd ! \ set-font
  R@ /control + DUP 0!  R@ c.value !
  CELL" edit" R@ c.type !
  R> c.hwnd @ R> ( hwnd n)
  0 SWAP ROT W: em_LimitText SWAP SendMessageA
  place-end
  DOES>
  @ DUP C@ 0= IF
    DROP -1 ( строка пуста)
  ELSE
    Z>NUMBER 0= IF -1 THEN
  THEN ;

: пустая-строка? ( 'edit -- ?)
  >BODY DUP c.type @ CELL" edit" <>
  " пустая-строка: Элемент управления не содержит строку" ?error
  c.value @ C@ 0= ;

: Список ( --) place-begin
  CREATE HERE >R /control ALLOT
  100 R@ c.h ! 50 R@ c.w !  R@ c.y 0! R@ c.x 0!
  0 HINST id DUP R@ c.id ! hwnd R@ c.h @ R@ c.w @ R@ c.y @ R@ c.x @
  (* ws_Child ws_Visible ws_Vscroll ws_TabStop cbs_Dropdownlist *)
  "" " COMBOBOX" 0
  CreateWindowExA DUP 0= " Не могу создать список" ?error
  R@ c.hwnd !   -1 R@ c.value !
  \ обрабатываем список значений
  cnt-z 0!  max-tx 0!  max-ty 0!
  BEGIN
    REFILL 0= " Пропущен 'Конец-списка'" ?error
    TIB 12 S" Конец-списка" COMPARE
  WHILE
    0 TIB #TIB @ + C!
    TIB BEGIN ?DUP WHILE R@ c.hwnd @ add-to-list cnt-z 1+! REPEAT
  REPEAT REFILL DROP
  \ готово
  max-tx @ 30 + max-ty @ 2DUP R@ c.h ! R@ c.w !  where R@ c.y ! R@ c.x !
  1 R@ c.h @ 3 + cnt-z @ 1+ * R@ c.w @ R@ c.y @ R@ c.x @ R@ c.hwnd @ MoveWindow DROP
  R@ c.hwnd @ set-font
  CELL" list" R> c.type !
  place-end
  DOES> @ ;

\ возвращает адрес строки, находящейся в незащищенном пространстве (попросту в
\ HERE). Строку рекомендуется побыстрее куда-нибудь скопировать
: изСписка ( 'list n -- z)
  SWAP >BODY DUP c.type @ CELL" list" <>
  " изСписка: Передан не Список" ?error
  c.hwnd @ ( n hwnd) >R HERE SWAP W: cb_GetLBText R> SendMessageA
  -1 = IF 0 ELSE HERE THEN ;

\ получить переменную окружения
\ Полученную строку рекомендуется побыстрее куда-нибудь скопировать
: GETENV ( z -- z T / F)
  1000 HERE ROT GetEnvironmentVariableA
  IF HERE TRUE ELSE FALSE THEN ;

: <<  0 ?align ! ;
: ||  1 ?align ! ;
: >>  2 ?align ! ;

: % ( n--) DUP 1 100 WITHIN NOT " Значение процента <0 или >100" ?error
  %value ! ;

: RUN
  ['] my-error TO ERROR
  GetCommandLineA ASCIIZ>
  TIB SWAP C/L MIN DUP #TIB ! MOVE >IN 0!
  TIB C@ c: " = IF c: " ELSE BL THEN
  WORD DROP \ имя программы
  BL WORD COUNT
  ?DUP 0= IF " (c) 2000 Ю. Жиловец\nЗапуск: BLANK имя-файла" Окошко BYE THEN
  OVER C@ c: " = IF 2 - SWAP 1+ SWAP THEN ( убрал кавычки, если есть)
  2DUP + 0 SWAP C!
  WARNING 0!
  ['] INCLUDED CATCH CASE
    0 OF ( нет ошибок) ENDOF
    2 3 <OF< ( файл не найден или путь не найден )
        " Файл не найден" error ENDOF
    50 60 <OF< " Невозможно открыть сетевой файл" error ENDOF
    -2003 -2001 <OF< " ???" error ENDOF
    -300 OF " Не хватает памяти" error ENDOF
    0xC0000005 OF " Нарушение общей защиты (GPF)" error ENDOF
    -4 OF " Стек пуст" error ENDOF
    my-error ENDCASE
  BYE ;

REMOVE-ALL-CONSTANTS

0 TO SPF-INIT?
' RUN TO <MAIN>

' ANSI>OEM TO ANSI><OEM
TRUE TO ?GUI

ICONS: blank.ico blank16.ico
S" blank.exe" SAVE
BYE
