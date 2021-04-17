MODULE testdoubledispose3 ;

(* { dg-options "-fanalyzer" }  *)
(* { dg-do compile }  *)
(* { dg-warning "double-'DISPOSE' of 'head'" }  *)

FROM Storage IMPORT ALLOCATE, DEALLOCATE ;

TYPE
   list = POINTER TO RECORD
                        value: CARDINAL ;
                        next : list ;
                     END ;
VAR
   head: list ;
BEGIN
   NEW (head) ;
   NEW (head) ;
   DISPOSE (head) ;
   DISPOSE (head)
END testdoubledispose3.