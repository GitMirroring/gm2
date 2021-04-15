MODULE globalnilderef ;

FROM libc IMPORT printf ;

TYPE
   List = POINTER TO RECORD
                        value: CARDINAL ;
                        next : List ;
                     END ;

VAR
   l: List ;
BEGIN
   l^.value := 1 ;
   printf ("value is: %d\n", l^.value)
END globalnilderef.