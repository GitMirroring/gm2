MODULE testdoublefree2 ;

(* { dg-options "-fanalyzer" }  *)
(* { dg-do compile }  *)
(* { dg-warning "double-'free' of 'a'" }  *)

FROM libc IMPORT free ;
FROM SYSTEM IMPORT ADDRESS ;

VAR
   a: ADDRESS ;
BEGIN
   free (a) ;
   free (a)
END testdoublefree2.