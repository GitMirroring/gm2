(* concurrentstore.mod a concurrent test for ALLOCATE/DEALLOCATE.

Copyright (C) 2020 Free Software Foundation, Inc.
Contributed by Gaius Mulley <gaius.mulley@southwales.ac.uk>.

This file is part of GNU Modula-2.

GNU Modula-2 is free software; you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation; either version 3, or (at your option)
any later version.

GNU Modula-2 is distributed in the hope that it will be useful, but
WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
General Public License for more details.

Under Section 7 of GPL version 3, you are granted additional
permissions described in the GCC Runtime Library Exception, version
3.1, as published by the Free Software Foundation.

You should have received a copy of the GNU General Public License and
a copy of the GCC Runtime Library Exception along with this program;
see the files COPYING3 and COPYING.RUNTIME respectively.  If not, see
<http://www.gnu.org/licenses/>.  *)

MODULE concurrentstore ;

FROM Storage IMPORT ALLOCATE, DEALLOCATE ;
FROM Processes IMPORT Create, Start, StopMe, SuspendMe, Activate, SuspendMeAndActivate, ProcessId, Me ;
FROM libc IMPORT printf, exit ;
FROM SYSTEM IMPORT ADDRESS ;

CONST
   maxProcesses    = 100 ;
   maxStorageItems = 100 ;
   stackSpace      = 1 * 1024 * 1024 ;
   maxTests        = 100 ;

VAR
   processes: ARRAY [1..maxProcesses] OF ProcessId ;
   heap     : ARRAY [1..maxProcesses] OF ARRAY [1..maxStorageItems] OF ADDRESS ;


(*
   createThreads -
*)

PROCEDURE createThreads ;
VAR
   t: INTEGER ;
BEGIN
   FOR t := 1 TO maxProcesses DO
      Create (stressAllocation, stackSpace, -1, NIL, processes[t])
   END
END createThreads ;


(*
   stressAllocation -
*)

PROCEDURE stressAllocation ;
VAR
   looping,
   count,
   a, tid : CARDINAL ;
BEGIN
   tid := Find (Me ()) ;
   count := 0 ;
   looping := 0 ;
   LOOP
      FOR a := 1 TO maxStorageItems DO
         ALLOCATE (heap[tid][a], a)
      END ;
      FOR a := 1 TO maxStorageItems DO
         DEALLOCATE (heap[tid][a], a)
      END ;
      INC (count) ;
      IF count = maxTests
      THEN
         printf ("process %d completed %d allocate/deallocates\n",
                 tid, count * maxTests) ;
         INC (looping) ;
         IF looping = 10
         THEN
            printf ("all done now\n") ;
            exit (0)
         END
      END
   END
END stressAllocation ;


(*
   Find -
*)

PROCEDURE Find (id: ProcessId) : CARDINAL ;
VAR
   c: CARDINAL ;
BEGIN
   FOR c := 1 TO maxProcesses DO
      IF processes[c] = id
      THEN
         RETURN c
      END
   END ;
   HALT
END Find ;


PROCEDURE parallelRun ;
VAR
   c: CARDINAL ;
BEGIN
   FOR c := 1 TO maxProcesses DO
      Activate (processes[c])
   END ;
   printf ("all complete\n") ;
   SuspendMe
END parallelRun ;


BEGIN
   printf ("starting concurrentstore test\n") ;
   createThreads ;
   printf ("running all threads\n") ;
   parallelRun
END concurrentstore.
