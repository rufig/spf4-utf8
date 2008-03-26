REQUIRE EMBODY    ~pinka/spf/forthml/index.f

`../data/list-plain.f.xml EMBODY

`stream-mem.L1.f.xml EMBODY

( Простой бинарый поток данных в динамически распределяемой памяти.
  При исчерпании очередного блока памяти создается новый блок,
  блоки связываются в список. Размер каждого следующего блока
  адаптируется под объем данных для уменьшения общего числа блоков.
  При чтении полностью вычитанные блоки освобождаются.
  Когда читать больше нечего -- длина прочитанного 0.
)


 \ stream-mem-hidden ALSO!

 S" abc" write
 HERE 100 readout TYPE CR

 HERE 10000 write
 HERE 10000 write
 HERE 50000 readout SWAP . . CR
 HERE 50000 readout SWAP . . CR
 HERE 50000 readout SWAP . . CR
 HERE 50000 readout SWAP . . CR
 CR
 HERE 10000 write
 HERE 10000 write
 next-chunk SWAP . . CR
 next-chunk SWAP . . CR
 next-chunk SWAP . . CR

