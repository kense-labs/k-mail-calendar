---- MODULE Contract ----
\* sync: 9f0c0d81ca94466b582795d81231544ec6f12831
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@9f0c0d8
\* anchor accepted: verification/model.k:5@9f0c0d8
\* anchor post: verification/model.k:5@9f0c0d8
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3}
Observed == {1,2,3}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@9f0c0d8
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
