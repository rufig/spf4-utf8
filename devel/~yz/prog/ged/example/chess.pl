# Расстановка шахмат для GED
# 1.01

############################################
$IN =  "z:/";
$OUT = "z:/";
$TMPFILE="d:/prog/gchess/pos.ged";
$GED="d:\\prog\\ged\\ged.exe";

generate("Ш1");
generate("Ш2");

############################################

use dos2win;

sub err
# str
{
 print win2dos $_[0]."\n";
 $_=<STDIN>;
 die();
}

sub nextstr
{
 $_=<F>; chomp;
 s/<[^>]*>//g;
 return $_;
}

sub generate
# filename
{
 my($s);
 my(@arr) = glob($IN.$_[0]."*.txt");
 return if (@arr == 0);
 print "\n",win2dos($arr[0]."\n");
 open(F,$arr[0]) or return;
 open(TMP,">$TMPFILE");
 $filename = $_[0];
 $_ = nextstr();
 $title = nextstr();
 print TMP "\" $title\" Подпись\n";
 $_ = nextstr();
 err("Пропущено 'Б:' в файле $arr[0]") if (s/^Б:\s?// != 1);
 print TMP "Белые\n";
 parse($_);
 $_ = nextstr();
 err("Пропущено 'Ч:' в файле $arr[0]") if (s/^Ч:\s?// != 1);
 print TMP "Черные\n";
 parse($_);
 print TMP "\" $OUT"."$filename.tif\" Сохранить-ч/б";
 close(TMP);
 close(F);
 system("$GED chess.ged");
 unlink($TMPFILE);
}

sub parse
# string
{
 my($i,$t,$p,$ver,$hor);
 $_ = $_[0];
 s/\s//g;
 s/\.//g;
 s/пп/П/;
 s/Пп/П/;
 foreach $i (split(/,/,$_))
 {
  # фигура
  $i =~ s/(.)(\d)$//;
  $i =~ tr/KpC/КрС/;
  $ver=$1; $hor=$2;
  $i = "П" if ($i eq "");
  err("Неправильная фигура: $i") if ($i !~ /^(Кр|Ф|Л|К|С|П)$/);
  print TMP "$1 ";
  # вертикаль
  $ver =~ tr/абсдефгх/abcdefgh/;
  err("Неправильная вертикаль: $ver") if ($ver !~ /^(a|b|c|d|e|f|g|h)$/);
  print TMP "$1 ";
  # горизонталь
  err("Неправильная горизонталь: $hor") if ($hor > 8);
  print TMP "$hor Поставить\n";
 }
}
