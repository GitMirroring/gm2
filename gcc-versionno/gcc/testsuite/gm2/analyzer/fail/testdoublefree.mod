MODULE testdoublefree ;

(* { dg-options "-fanalyzer" }  *)
(* { dg-do compile }  *)
(* { dg-warning "use double-'free' of 'a'" }  *)

FROM libc IMPORT malloc, free ;
FROM SYSTEM IMPORT ADDRESS ;

VAR
   a: ADDRESS ;
BEGIN
   a := malloc (100) ;
   free (a) ;
   free (a)
END testdoublefree.