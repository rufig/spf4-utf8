\ 18.Feb.2007
( Транслятор ForthML

Использование
  S" url-of.f.xml" EMBODY
  -- создает объект по указанной модели в текущем контексте


Ограничения
  -- пока транслятор не многопоточен.
)

\ REQUIRE EXC-DUMP2   ~pinka/spf/exc-dump.f
REQUIRE [UNDEFINED]     lib/include/tools.f
REQUIRE AsQName         ~pinka/samples/2006/syntax/qname.f \ понятие однословных строк в виде `abc
REQUIRE getAttributeNS  ~pinka/lib/lin/xml/libxml2-dom.f
REQUIRE FINE-HEAD       ~pinka/samples/2005/lib/split-white.f
REQUIRE Require         ~pinka/lib/ext/requ.f

MODULE: forthml-support

REQUIRE GERM-A  ~pinka/spf/compiler/index.f

VARIABLE cnode-a

Include cdomnode.immutable.f

EXPORT

Require gtNUMBER aliases.f \ набор синонимов

DEFINITIONS

Include ttext-index.auto.f \ в виде простейшего форт-текста
\ предоставляет T-TEXT -- слово для трансляции текста,
\ ядро для трансляции xml-дерева и переменную STATE

Include ~pinka/fml/forthml-rules.f \ в виде простейшего форт-текста
\ набор правил для трансляции ForthML

EXPORT

`EMBODY `EMBODY aka

;MODULE
