MODULE disposenoalloc ;

(* { dg-options "-fanalyzer" }  *)
(* { dg-do compile }  *)
(* { dg-warning "'DISPOSE' of 'head' which points to memory not on the heap" }  *)

FROM Storage IMPORT ALLOCATE, DEALLOCATE ;
FROM SYSTEM IMPORT ADR ;

TYPE
   list = POINTER TO RECORD
                        value: CARDINAL ;
                        next : list ;
                     END ;
VAR
   head: list ;

BEGIN
   head := ADR (head) ;
   DISPOSE (head)
END disposenoalloc.
