MODULE localnilderef ;

(* { dg-options "-fanalyzer -g -c -fauto-init" }  *)
(* { dg-do compile }  *)
(* { dg-warning "dereference of NULL '0B'" }  *)


FROM libc IMPORT printf ;

TYPE
   List = POINTER TO RECORD
                        value: CARDINAL ;
                        next : List ;
                     END ;

PROCEDURE test ;
VAR
   l: List ;
BEGIN
   l^.value := 1 ;
   printf ("value is: %d\n", l^.value)
END test ;

BEGIN
   test
END localnilderef.