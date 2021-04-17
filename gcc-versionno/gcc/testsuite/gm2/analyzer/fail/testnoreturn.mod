MODULE testnoreturn ;

(* --fixme-- modify the analyzer to detect M2RTS_NoReturnException etc.  *)
(* { dg-options "-fsoft-check-all" }  *)
(* { dg-do compile }  *)

PROCEDURE foo (i, j: CARDINAL) : CARDINAL ;
BEGIN
   IF i = j
   THEN
      RETURN i
   END ;
   (* { dg-error "this function will exit without executing a RETURN statement" }  *)
END foo ;

VAR
   x: CARDINAL ;
BEGIN
   x := foo (1, 2)
END testnoreturn.
