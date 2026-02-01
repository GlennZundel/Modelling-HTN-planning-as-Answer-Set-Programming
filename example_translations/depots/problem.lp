#program base.
% Object declarations
depot(depot0).
distributor(distributor0).
distributor(distributor1).
truck(truck0).
truck(truck1).
pallet(pallet0).
pallet(pallet1).
pallet(pallet2).
crate(crate0).
crate(crate1).
crate(crate2).
crate(crate3).
crate(crate4).
crate(crate5).
hoist(hoist0).
hoist(hoist1).
hoist(hoist2).

% Initial state
in_state(at(pallet0, depot0), 0).
in_state(clear(crate1), 0).
in_state(at(pallet1, distributor0), 0).
in_state(clear(crate4), 0).
in_state(at(pallet2, distributor1), 0).
in_state(clear(crate5), 0).
in_state(at(truck0, depot0), 0).
in_state(at(truck1, distributor0), 0).
in_state(at(hoist0, depot0), 0).
in_state(available(hoist0), 0).
in_state(at(hoist1, distributor0), 0).
in_state(available(hoist1), 0).
in_state(at(hoist2, distributor1), 0).
in_state(available(hoist2), 0).
in_state(at(crate0, distributor0), 0).
in_state(on(crate0, pallet1), 0).
in_state(at(crate1, depot0), 0).
in_state(on(crate1, pallet0), 0).
in_state(at(crate2, distributor1), 0).
in_state(on(crate2, pallet2), 0).
in_state(at(crate3, distributor0), 0).
in_state(on(crate3, crate0), 0).
in_state(at(crate4, distributor0), 0).
in_state(on(crate4, crate3), 0).
in_state(at(crate5, distributor1), 0).
in_state(on(crate5, crate2), 0).

% HTN Tasks
taskTBA(do_put_on(crate1, pallet2, "init_0"), 0).
#program step(t).
taskTBA(do_put_on(crate2, pallet0, "init_1"), t) :- causable(do_put_on(crate1, pallet2, "init_0"), 0, t), t >= 0, time(t).
taskTBA(do_put_on(crate4, pallet1, "init_2"), t) :- causable(do_put_on(crate2, pallet0, "init_1"), TT, t), t >= TT, time(TT), time(t).
taskTBA(do_put_on(crate0, crate1, "init_3"), t) :- causable(do_put_on(crate4, pallet1, "init_2"), TT2, t), t >= TT2, time(TT2), time(t).
taskTBA(do_put_on(crate3, crate2, "init_4"), t) :- causable(do_put_on(crate0, crate1, "init_3"), TT3, t), t >= TT3, time(TT3), time(t).
taskTBA(do_put_on(crate5, crate0, "init_5"), t) :- causable(do_put_on(crate3, crate2, "init_4"), TT4, t), t >= TT4, time(TT4), time(t).

% Goal verification
plan_found(t) :- causable(do_put_on(crate5, crate0, "init_5"), TT5, t), t >= TT5, time(t), time(TT5), in_state(on(crate0, crate1), t), in_state(on(crate1, pallet2), t), in_state(on(crate2, pallet0), t), in_state(on(crate3, crate2), t), in_state(on(crate4, pallet1), t), in_state(on(crate5, crate0), t).