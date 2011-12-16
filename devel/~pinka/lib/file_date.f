\ 20.Jul.2002 Sat 14:02
\ $Id: devel/~pinka/lib/file_date.f,v since-a2a6ba9 2011/12/16 19:48:49 ruv Exp $

REQUIRE FILE-FILETIME-A ~pinka/lib/win/file-info-time.f

: FILE-CTIME ( h -- ftime-lo ftime-hi ior )
  FILE-FILETIME-C
;
: FILE-WTIME ( h -- ftime-lo ftime-hi ior )
  FILE-FILETIME-W
;
: FILE-ATIME ( h -- ftime-lo ftime-hi ior )
  FILE-FILETIME-A
;

\ -- for the backward compatibility
