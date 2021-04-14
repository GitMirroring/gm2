MODULE testdoubledispose2 ;

(* dg-warning "double-'DISPOSE' of 'head'" *)

FROM Storage IMPORT ALLOCATE, DEALLOCATE ;

TYPE
   list = POINTER TO RECORD
                        value: CARDINAL ;
                        next : list ;
                     END ;
VAR
   head: list ;
BEGIN
   DISPOSE (head) ;
   DISPOSE (head)
END testdoubledispose2.