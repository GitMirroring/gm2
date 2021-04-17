MODULE uncheckedmalloc ;

(* { dg-options "-fanalyzer" }  *)
(* { dg-do compile }  *)
(* { dg-warning "dereference of possibly-NULL '_T25'" }  *)

FROM libc IMPORT malloc, free ;
FROM SYSTEM IMPORT SIZE ;

TYPE
   List = POINTER TO RECORD
                        value: CARDINAL ;
                        next : List ;
                     END ;

VAR
   l: List ;
BEGIN
   l := malloc (SIZE (List)) ;
   l^.value := 1 ;
   l^.next := NIL ;
   free (l)
END uncheckedmalloc.