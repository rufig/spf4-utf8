\ 18.Feb.2007
\ $Id: devel/~pinka/spf/forthml/index.f,v since-2f0f4c5 2007/04/24 13:41:32 ruv Exp $
( Транслятор ForthML [как расширение к SPF4]

Использование
  S" url-of.f.xml" EMBODY [ i*x c-addrz u -- j*x ]
  -- создает объект по указанной модели в текущем контексте


Ограничения
  -- пока транслятор не многопоточен.
)

REQUIRE EXC-DUMP2   ~pinka/spf/exc-dump.f

REQUIRE [UNDEFINED]     lib/include/tools.f
REQUIRE EQUAL           ~pinka/spf/string-equal.f
REQUIRE AsQName         ~pinka/samples/2006/syntax/qname.f \ понятие однословных строк в виде `abc
REQUIRE getAttributeNS  ~pinka/lib/lin/xml/libxml2-dom.f
REQUIRE SPLIT-          ~pinka/samples/2005/lib/split.f
REQUIRE FINE-HEAD       ~pinka/samples/2005/lib/split-white.f
REQUIRE Require         ~pinka/lib/ext/requ.f

MODULE: forthml-support

EXPORT  CONTEXT @  CONSTANT forthml-hidden  DEFINITIONS

[UNDEFINED] &

REQUIRE GERM-A  ~pinka/spf/compiler/index.f

        [IF]    EXPORT
: & & ;
                DEFINITIONS
        [THEN]

VARIABLE cnode-a

Include cdomnode.immutable.f

EXPORT

Require gtNUMBER aliases.f \ набор синонимов

DEFINITIONS

?C-JMP TRUE TO ?C-JMP  \ включение хвостовой оптимизации: [CALL XXX][RET] --> [JMP XXX]
                       \ актуально для цепочки обработчиков.

Include ttext-index.auto.f \ в виде простейшего форт-текста
\ предоставляет T-PLAIN -- слово для трансляции текста,
\ ядро для трансляции xml-дерева, переменные состояния M и STATE

..: AT-PROCESS-STARTING _document-storage 0! ;.. \ для  model/trans/document-context.f.xml

UNIX-LINES
Include ~pinka/fml/forthml-core.f \ базовый набор слов (правил) ForthML
DOS-LINES

: EMBODY ( i*x url-a url-u -- j*x )
\ set and restore CURFILE (spf4 specific)
  CURFILE @ >R   2DUP HEAP-COPY CURFILE !
    ['] EMBODY CATCH
  CURFILE @ FREE THROW   R> CURFILE !
    THROW
;

\ лексикон ForthML первого уровня:
`~pinka/fml/src/rules-common.f.xml FIND-FULLNAME EMBODY
`~pinka/fml/src/rules-forth.f.xml  FIND-FULLNAME EMBODY

\ расширение лексикона ForthML до второго уровня:
`~pinka/model/lib/string/match-white.f.xml  FIND-FULLNAME EMBODY
`~pinka/model/trans/rules-std.f.xml         FIND-FULLNAME EMBODY
`~pinka/model/trans/split-line.f.xml        FIND-FULLNAME EMBODY
`~pinka/model/trans/rules-ext.f.xml         FIND-FULLNAME EMBODY
`~pinka/model/trans/rules-string.f.xml      FIND-FULLNAME EMBODY

\ отображение URI-баз (например, http://forth.org.ru/ на каталог локальной файловой системы)
`~pinka/model/trans/xml-uri-map.f.xml       FIND-FULLNAME EMBODY


TO ?C-JMP  \ оставлять включенным нельзя, т.к. дает глюки для r-чувствительных слов.


EXPORT

`EMBODY             2DUP aka

`CONTAINS           2DUP aka
`STARTS-WITH        2DUP aka
`ENDS-WITH          2DUP aka
`SUBSTRING-AFTER    2DUP aka
`SUBSTRING-BEFORE   2DUP aka
`SPLIT-             2DUP aka
`SPLIT              2DUP aka
`MATCH-STARTS       2DUP aka


`IS-WHITE           2DUP aka
`FINE-HEAD          2DUP aka
`FINE-TAIL          2DUP aka
`SPLIT-WHITE-FORCE  2DUP aka
`-SPLIT-WHITE-FORCE 2DUP aka
`UNBROKEN           2DUP aka
`WORD|TAIL          2DUP aka

`T-PLAIN            2DUP aka

;MODULE
\ ALSO forthml-support
