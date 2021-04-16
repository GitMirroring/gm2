MODULE testnoreturn ;


PROCEDURE foo (i, j: CARDINAL) : CARDINAL ;
BEGIN
   IF i = j
   THEN
      RETURN i
   END ;
   (* missing RETURN.  *)
END foo ;

VAR
   x: CARDINAL ;
BEGIN
   x := foo (1, 2)
END testnoreturn.
