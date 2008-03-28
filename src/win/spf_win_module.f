\ $Id: src/win/spf_win_module.f,v since-92ef031 2006/12/04 21:16:00 ygreks Exp $

: is_path_delimiter ( c -- flag )
  DUP [CHAR] \ = SWAP [CHAR] / = OR
;

: ModuleName ( -- addr u )
  1024 SYSTEM-PAD 0 GetModuleFileNameA
  SYSTEM-PAD SWAP
;
