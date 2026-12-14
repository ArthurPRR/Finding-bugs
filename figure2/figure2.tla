
------------------------------- MODULE figure2 -------------------------------
EXTENDS Naturals, TLC

(*
--algorithm Figure2 {

  variables
    mThread = 0,       (* 0: not initialized, 1: initialized *)
    childStarted = FALSE,
    badRead = FALSE;

  process (T1 = 1)
  {
  create:
      childStarted := TRUE;

  initialize:
      mThread := 1;

  done1:
      skip;
  }

  process (T2 = 2)
  {
  wait:
      await childStarted;

  read:
      badRead := (mThread = 0);

  done2:
      skip;
  }

}
*)
\* BEGIN TRANSLATION (chksum(pcal) = "eef746d9" /\ chksum(tla) = "ba5bc90")
VARIABLES pc, mThread, childStarted, badRead

vars == << pc, mThread, childStarted, badRead >>

ProcSet == {1} \cup {2}

Init == (* Global variables *)
        /\ mThread = 0
        /\ childStarted = FALSE
        /\ badRead = FALSE
        /\ pc = [self \in ProcSet |-> CASE self = 1 -> "create"
                                        [] self = 2 -> "wait"]

create == /\ pc[1] = "create"
          /\ childStarted' = TRUE
          /\ pc' = [pc EXCEPT ![1] = "initialize"]
          /\ UNCHANGED << mThread, badRead >>

initialize == /\ pc[1] = "initialize"
              /\ mThread' = 1
              /\ pc' = [pc EXCEPT ![1] = "done1"]
              /\ UNCHANGED << childStarted, badRead >>

done1 == /\ pc[1] = "done1"
         /\ TRUE
         /\ pc' = [pc EXCEPT ![1] = "Done"]
         /\ UNCHANGED << mThread, childStarted, badRead >>

T1 == create \/ initialize \/ done1

wait == /\ pc[2] = "wait"
        /\ childStarted
        /\ pc' = [pc EXCEPT ![2] = "read"]
        /\ UNCHANGED << mThread, childStarted, badRead >>

read == /\ pc[2] = "read"
        /\ badRead' = (mThread = 0)
        /\ pc' = [pc EXCEPT ![2] = "done2"]
        /\ UNCHANGED << mThread, childStarted >>

done2 == /\ pc[2] = "done2"
         /\ TRUE
         /\ pc' = [pc EXCEPT ![2] = "Done"]
         /\ UNCHANGED << mThread, childStarted, badRead >>

T2 == wait \/ read \/ done2

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == T1 \/ T2
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

NoBadRead == (badRead = FALSE)

=============================================================================