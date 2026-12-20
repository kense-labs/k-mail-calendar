---- MODULE Contract ----
\* sync: 3d7ced96b6c9542ad9428731e88fd09549b5e0de
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@3d7ced9
\* anchor accepted: verification/model.k:5@3d7ced9
\* anchor post: verification/model.k:5@3d7ced9
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3}
Observed == {1,2,3}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@3d7ced9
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
