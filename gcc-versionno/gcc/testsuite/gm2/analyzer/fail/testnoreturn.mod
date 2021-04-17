MODULE testnoreturn ;

(* --fixme-- modify the analyzer to detect M2RTS_NoReturnException etc.  *)
(* { dg-options "-fsoft-check-all -O" }  *)
(* { dg-do compile }  *)

PROCEDURE foo (i, j: CARDINAL) : CARDINAL ;
BEGIN
   IF i = j
   THEN
      RETURN i
   END ;
END foo ;   (* { dg-error ".*this function will exit without executing a RETURN statement.*" }  *)

VAR
   x: CARDINAL ;
BEGIN
   x := foo (1, 2)
END testnoreturn.
