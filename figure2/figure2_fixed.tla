---------------------------- MODULE figure2_fixed ----------------------------
EXTENDS Naturals, TLC

(*
--algorithm Figure2Fixed { (**)

  variables
    mThread = 0, 
    childStarted = FALSE,
    ready = FALSE,
    badRead = FALSE;

  process (T1 = 1)
  {
  create:
      childStarted := TRUE;

  initialize:
      mThread := 1;

  signal:
      ready := TRUE;

  done1:
      skip;
  }

  process (T2 = 2)
  {
  wait:
      await childStarted;

  waitReady:
      await ready;

  read:
      badRead := (mThread = 0);

  done2:
      skip;
  }

}
*)
\* BEGIN TRANSLATION (chksum(pcal) = "c1d0f854" /\ chksum(tla) = "83bc1522")
VARIABLES pc, mThread, childStarted, ready, badRead

vars == << pc, mThread, childStarted, ready, badRead >>

ProcSet == {1} \cup {2}

Init == (* Global variables *)
        /\ mThread = 0
        /\ childStarted = FALSE
        /\ ready = FALSE
        /\ badRead = FALSE
        /\ pc = [self \in ProcSet |-> CASE self = 1 -> "create"
                                        [] self = 2 -> "wait"]

create == /\ pc[1] = "create"
          /\ childStarted' = TRUE
          /\ pc' = [pc EXCEPT ![1] = "initialize"]
          /\ UNCHANGED << mThread, ready, badRead >>

initialize == /\ pc[1] = "initialize"
              /\ mThread' = 1
              /\ pc' = [pc EXCEPT ![1] = "signal"]
              /\ UNCHANGED << childStarted, ready, badRead >>

signal == /\ pc[1] = "signal"
          /\ ready' = TRUE
          /\ pc' = [pc EXCEPT ![1] = "done1"]
          /\ UNCHANGED << mThread, childStarted, badRead >>

done1 == /\ pc[1] = "done1"
         /\ TRUE
         /\ pc' = [pc EXCEPT ![1] = "Done"]
         /\ UNCHANGED << mThread, childStarted, ready, badRead >>

T1 == create \/ initialize \/ signal \/ done1

wait == /\ pc[2] = "wait"
        /\ childStarted
        /\ pc' = [pc EXCEPT ![2] = "waitReady"]
        /\ UNCHANGED << mThread, childStarted, ready, badRead >>

waitReady == /\ pc[2] = "waitReady"
             /\ ready
             /\ pc' = [pc EXCEPT ![2] = "read"]
             /\ UNCHANGED << mThread, childStarted, ready, badRead >>

read == /\ pc[2] = "read"
        /\ badRead' = (mThread = 0)
        /\ pc' = [pc EXCEPT ![2] = "done2"]
        /\ UNCHANGED << mThread, childStarted, ready >>

done2 == /\ pc[2] = "done2"
         /\ TRUE
         /\ pc' = [pc EXCEPT ![2] = "Done"]
         /\ UNCHANGED << mThread, childStarted, ready, badRead >>

T2 == wait \/ waitReady \/ read \/ done2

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