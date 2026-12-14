--------------------------- MODULE figure1_fixed ---------------------------
EXTENDS Naturals, TLC

(* --algorithm MySQLFixed
variables
    proc_info = TRUE,
    mutex = FALSE;

process Thread1 = "T1"
{
Acquire1:
    await mutex = FALSE;
    mutex := TRUE;

S1: if (proc_info = TRUE) then
S2:     assert proc_info = TRUE;
    endif

Release1:
    mutex := FALSE;

End1:
    skip;
}

process Thread2 = "T2"
{
Acquire2:
    await mutex = FALSE;
    mutex := TRUE;

S3: proc_info := FALSE;

Release2:
    mutex := FALSE;

End2:
    skip;
}

end algorithm; *)
\* BEGIN TRANSLATION (chksum(pcal) = "a3a865b3" /\ chksum(tla) = "68c64046")
VARIABLES pc, proc_info, mutex

vars == << pc, proc_info, mutex >>

ProcSet == {"T1"} \cup {"T2"}

Init == (* Global variables *)
        /\ proc_info = TRUE
        /\ mutex = FALSE
        /\ pc = [self \in ProcSet |-> CASE self = "T1" -> "Acquire1"
                                        [] self = "T2" -> "Acquire2"]

Acquire1 == /\ pc["T1"] = "Acquire1"
            /\ mutex = FALSE
            /\ mutex' = TRUE
            /\ pc' = [pc EXCEPT !["T1"] = "S1"]
            /\ UNCHANGED proc_info

S1 == /\ pc["T1"] = "S1"
      /\ IF (proc_info = TRUE)
            THEN /\ pc' = [pc EXCEPT !["T1"] = "S2"]
            ELSE /\ pc' = [pc EXCEPT !["T1"] = "Release1"]
      /\ UNCHANGED << proc_info, mutex >>

S2 == /\ pc["T1"] = "S2"
      /\ Assert(proc_info = TRUE, 
                "Failure of assertion at line 23, column 5.")
      /\ pc' = [pc EXCEPT !["T1"] = "Release1"]
      /\ UNCHANGED << proc_info, mutex >>

Release1 == /\ pc["T1"] = "Release1"
            /\ mutex' = FALSE
            /\ pc' = [pc EXCEPT !["T1"] = "Done1"]
            /\ UNCHANGED proc_info

Done1 == /\ pc["T1"] = "Done1"
         /\ TRUE
         /\ pc' = [pc EXCEPT !["T1"] = "Done"]
         /\ UNCHANGED << proc_info, mutex >>

Thread1 == Acquire1 \/ S1 \/ S2 \/ Release1 \/ Done1

Acquire2 == /\ pc["T2"] = "Acquire2"
            /\ mutex = FALSE
            /\ mutex' = TRUE
            /\ pc' = [pc EXCEPT !["T2"] = "S3"]
            /\ UNCHANGED proc_info

S3 == /\ pc["T2"] = "S3"
      /\ proc_info' = FALSE
      /\ pc' = [pc EXCEPT !["T2"] = "Release2"]
      /\ mutex' = mutex

Release2 == /\ pc["T2"] = "Release2"
            /\ mutex' = FALSE
            /\ pc' = [pc EXCEPT !["T2"] = "Done2"]
            /\ UNCHANGED proc_info

Done2 == /\ pc["T2"] = "Done2"
         /\ TRUE
         /\ pc' = [pc EXCEPT !["T2"] = "Done"]
         /\ UNCHANGED << proc_info, mutex >>

Thread2 == Acquire2 \/ S3 \/ Release2 \/ Done2

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == Thread1 \/ Thread2
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

=============================================================================
