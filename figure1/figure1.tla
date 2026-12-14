
------------------------------ MODULE figure1 ------------------------------
EXTENDS Naturals, TLC

(* --algorithm MySQLBug

variables
    proc_info = TRUE;


process (Thread1 = "T1")
{
S1:     if (proc_info = TRUE) then
S2:         assert proc_info = TRUE;
End:    skip;
}

process (Thread2 = "T2")
{
S3:     proc_info := FALSE;
}

end algorithm; *)

\* BEGIN TRANSLATION
VARIABLES pc, proc_info

vars == << pc, proc_info >>

ProcSet == {"T1"} \cup {"T2"}

Init == (* Global variables *)
        /\ proc_info = TRUE
        /\ pc = [self \in ProcSet |-> CASE self = "T1" -> "S1"
                                        [] self = "T2" -> "S3"]

S1 == /\ pc["T1"] = "S1"
      /\ IF (proc_info = TRUE)
            THEN /\ pc' = [pc EXCEPT !["T1"] = "S2"]
            ELSE /\ pc' = [pc EXCEPT !["T1"] = "End"]
      /\ UNCHANGED proc_info

S2 == /\ pc["T1"] = "S2"
      /\ Assert(proc_info = TRUE, 
                "Failure of assertion at line 19, column 9.")
      /\ pc' = [pc EXCEPT !["T1"] = "End"]
      /\ UNCHANGED proc_info

End == /\ pc["T1"] = "End"
       /\ TRUE
       /\ pc' = [pc EXCEPT !["T1"] = "Done"]
       /\ UNCHANGED proc_info

Thread1 == S1 \/ S2 \/ End

S3 == /\ pc["T2"] = "S3"
      /\ proc_info' = FALSE
      /\ pc' = [pc EXCEPT !["T2"] = "Done"]

Thread2 == S3

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == Thread1 \/ Thread2
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

=============================================================================
