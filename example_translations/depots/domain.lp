#script (python)
import hashlib
import clingo

def id(*args):
    input_str = '#'.join(str(arg) for arg in args)
    hash_val = hashlib.sha256(input_str.encode()).hexdigest()[:12]
    return clingo.String(hash_val)
#end.

#program base.
% Primitive tasks (actions)

% Type hierarchy
place(XX) :- depot(XX).
place(XX) :- distributor(XX).
locatable(XX) :- truck(XX).
locatable(XX) :- hoist(XX).
locatable(XX) :- surface(XX).
surface(XX) :- pallet(XX).
surface(XX) :- crate(XX).

% Atom definitions
atom(at(X, Y)) :- locatable(X), place(Y).
atom(on(X, Y)) :- crate(X), surface(Y).
atom(in(X, Y)) :- crate(X), truck(Y).
atom(lifting(X, Y)) :- hoist(X), crate(Y).
atom(available(X)) :- hoist(X).
atom(clear(X)) :- surface(X).

#program step(t).
causable(drive(X, Y, Z, ID), t-1, t) :- taskTBA(drive(X, Y, Z, ID), t-1), truck(X), place(Y), place(Z).
out_state(at(X, Y), t) :- taskTBA(drive(X, Y, Z, ID), t-1).
in_state(at(X, Z), t) :- taskTBA(drive(X, Y, Z, ID), t-1).

causable(lift(X, Y, Z, P, ID), t-1, t) :- taskTBA(lift(X, Y, Z, P, ID), t-1), hoist(X), crate(Y), surface(Z), place(P).
out_state(at(Y, P), t) :- taskTBA(lift(X, Y, Z, P, ID), t-1).
in_state(lifting(X, Y), t) :- taskTBA(lift(X, Y, Z, P, ID), t-1).
out_state(clear(Y), t) :- taskTBA(lift(X, Y, Z, P, ID), t-1).
out_state(available(X), t) :- taskTBA(lift(X, Y, Z, P, ID), t-1).
in_state(clear(Z), t) :- taskTBA(lift(X, Y, Z, P, ID), t-1).
out_state(on(Y, Z), t) :- taskTBA(lift(X, Y, Z, P, ID), t-1).

causable(drop(X, Y, Z, P, ID), t-1, t) :- taskTBA(drop(X, Y, Z, P, ID), t-1), hoist(X), crate(Y), surface(Z), place(P).
in_state(available(X), t) :- taskTBA(drop(X, Y, Z, P, ID), t-1).
out_state(lifting(X, Y), t) :- taskTBA(drop(X, Y, Z, P, ID), t-1).
in_state(at(Y, P), t) :- taskTBA(drop(X, Y, Z, P, ID), t-1).
out_state(clear(Z), t) :- taskTBA(drop(X, Y, Z, P, ID), t-1).
in_state(clear(Y), t) :- taskTBA(drop(X, Y, Z, P, ID), t-1).
in_state(on(Y, Z), t) :- taskTBA(drop(X, Y, Z, P, ID), t-1).

causable(load(X, Y, Z, P, ID), t-1, t) :- taskTBA(load(X, Y, Z, P, ID), t-1), hoist(X), crate(Y), truck(Z), place(P).
out_state(lifting(X, Y), t) :- taskTBA(load(X, Y, Z, P, ID), t-1).
in_state(in(Y, Z), t) :- taskTBA(load(X, Y, Z, P, ID), t-1).
in_state(available(X), t) :- taskTBA(load(X, Y, Z, P, ID), t-1).

causable(unload(X, Y, Z, P, ID), t-1, t) :- taskTBA(unload(X, Y, Z, P, ID), t-1), hoist(X), crate(Y), truck(Z), place(P).
out_state(in(Y, Z), t) :- taskTBA(unload(X, Y, Z, P, ID), t-1).
out_state(available(X), t) :- taskTBA(unload(X, Y, Z, P, ID), t-1).
in_state(lifting(X, Y), t) :- taskTBA(unload(X, Y, Z, P, ID), t-1).

causable(nop(ID), t-1, t) :- taskTBA(nop(ID), t-1).

% Method selection rules

1 { m0_do_put_on(do_put_on(C, S2, ID), t) : crate(C), surface(S2); m1_do_put_on(do_put_on(C, S2, ID), P, H, t) : crate(C), surface(S2), place(P), hoist(H); m2_do_put_on(do_put_on(C, S2, ID), P, T, H, t) : crate(C), surface(S2), place(P), truck(T), hoist(H); m3_do_put_on(do_put_on(C, S2, ID), S1, P1, T, P2, t) : crate(C), surface(S2), surface(S1), place(P1), truck(T), place(P2) } 1 :- time(t), taskTBA(do_put_on(C, S2, ID), t).

1 { m4_do_clear(do_clear(S1, P1, ID), t) : surface(S1), place(P1); m5_do_clear(do_clear(S1, P1, ID), C, T, H1, t) : surface(S1), place(P1), crate(C), truck(T), hoist(H1) } 1 :- time(t), taskTBA(do_clear(S1, P1, ID), t).

1 { m6_do_get_truck(do_get_truck(T, P1, ID), t) : truck(T), place(P1); m7_do_get_truck(do_get_truck(T, P1, ID), P2, t) : truck(T), place(P1), place(P2) } 1 :- time(t), taskTBA(do_get_truck(T, P1, ID), t).

1 { m8_do_lift_crate(do_lift_crate(C, P, H, ID), T, t) : crate(C), place(P), hoist(H), truck(T); m9_do_lift_crate(do_lift_crate(C, P, H, ID), S, t) : crate(C), place(P), hoist(H), surface(S) } 1 :- time(t), taskTBA(do_lift_crate(C, P, H, ID), t).

1 { m10_do_load_truck(do_load_truck(C, S, P, T, ID), H, t) : crate(C), surface(S), place(P), truck(T), hoist(H) } 1 :- time(t), taskTBA(do_load_truck(C, S, P, T, ID), t).

1 { m11_do_unload_truck(do_unload_truck(C, S, P, T, ID), H, t) : crate(C), surface(S), place(P), truck(T), hoist(H) } 1 :- time(t), taskTBA(do_unload_truck(C, S, P, T, ID), t).

m_drive_wrapper(drive_wrapper(X, Y, Z, ID), t) :- time(t), taskTBA(drive_wrapper(X, Y, Z, ID), t), truck(X), place(Y), place(Z).

m_lift_wrapper(lift_wrapper(X, Y, Z, P, ID), t) :- time(t), taskTBA(lift_wrapper(X, Y, Z, P, ID), t), hoist(X), crate(Y), surface(Z), place(P).

m_drop_wrapper(drop_wrapper(X, Y, Z, P, ID), t) :- time(t), taskTBA(drop_wrapper(X, Y, Z, P, ID), t), hoist(X), crate(Y), surface(Z), place(P).

m_load_wrapper(load_wrapper(X, Y, Z, P, ID), t) :- time(t), taskTBA(load_wrapper(X, Y, Z, P, ID), t), hoist(X), crate(Y), truck(Z), place(P).

m_unload_wrapper(unload_wrapper(X, Y, Z, P, ID), t) :- time(t), taskTBA(unload_wrapper(X, Y, Z, P, ID), t), hoist(X), crate(Y), truck(Z), place(P).

% Checked State rules

checked_state_m0_do_put_on_0(on(C, S2), t) :- m0_do_put_on(do_put_on(C, S2, ID), t), in_state(on(C, S2), t).
checked_state_m1_do_put_on_0(at(C, P), t) :- m1_do_put_on(do_put_on(C, S2, ID), P, H, t), in_state(at(C, P), t).
checked_state_m2_do_put_on_0(in(C, T), t) :- m2_do_put_on(do_put_on(C, S2, ID), P, T, H, t), in_state(in(C, T), t).
checked_state_m3_do_put_on_typing(C, S2, S1, P1, T, P2, t) :- m3_do_put_on(do_put_on(C, S2, ID), S1, P1, T, P2, t).
checked_state_m4_do_clear_0(clear(S1), t) :- m4_do_clear(do_clear(S1, P1, ID), t), in_state(clear(S1), t).
checked_state_m4_do_clear_1(at(S1, P1), t) :- m4_do_clear(do_clear(S1, P1, ID), t), in_state(at(S1, P1), t).
checked_state_m5_do_clear_0(clear(S1), t) :- m5_do_clear(do_clear(S1, P1, ID), C, T, H1, t), not in_state(clear(S1), t).
checked_state_m5_do_clear_1(on(C, S1), t) :- m5_do_clear(do_clear(S1, P1, ID), C, T, H1, t), in_state(on(C, S1), t).
checked_state_m5_do_clear_2(at(S1, P1), t) :- m5_do_clear(do_clear(S1, P1, ID), C, T, H1, t), in_state(at(S1, P1), t).
checked_state_m5_do_clear_3(at(H1, P1), t) :- m5_do_clear(do_clear(S1, P1, ID), C, T, H1, t), in_state(at(H1, P1), t).
checked_state_m6_do_get_truck_0(at(T, P1), t) :- m6_do_get_truck(do_get_truck(T, P1, ID), t), in_state(at(T, P1), t).
checked_state_m7_do_get_truck_0(at(T, P1), t) :- m7_do_get_truck(do_get_truck(T, P1, ID), P2, t), not in_state(at(T, P1), t).
checked_state_m8_do_lift_crate_0(in(C, T), t) :- m8_do_lift_crate(do_lift_crate(C, P, H, ID), T, t), in_state(in(C, T), t).
checked_state_m8_do_lift_crate_1(at(H, P), t) :- m8_do_lift_crate(do_lift_crate(C, P, H, ID), T, t), in_state(at(H, P), t).
checked_state_m9_do_lift_crate_0(on(C, S), t) :- m9_do_lift_crate(do_lift_crate(C, P, H, ID), S, t), in_state(on(C, S), t).
checked_state_m9_do_lift_crate_1(at(C, P), t) :- m9_do_lift_crate(do_lift_crate(C, P, H, ID), S, t), in_state(at(C, P), t).
checked_state_m9_do_lift_crate_2(at(S, P), t) :- m9_do_lift_crate(do_lift_crate(C, P, H, ID), S, t), in_state(at(S, P), t).
checked_state_m9_do_lift_crate_3(at(H, P), t) :- m9_do_lift_crate(do_lift_crate(C, P, H, ID), S, t), in_state(at(H, P), t).
checked_state_m10_do_load_truck_0(at(C, P), t) :- m10_do_load_truck(do_load_truck(C, S, P, T, ID), H, t), in_state(at(C, P), t).
checked_state_m10_do_load_truck_1(at(S, P), t) :- m10_do_load_truck(do_load_truck(C, S, P, T, ID), H, t), in_state(at(S, P), t).
checked_state_m10_do_load_truck_2(on(C, S), t) :- m10_do_load_truck(do_load_truck(C, S, P, T, ID), H, t), in_state(on(C, S), t).
checked_state_m10_do_load_truck_3(at(H, P), t) :- m10_do_load_truck(do_load_truck(C, S, P, T, ID), H, t), in_state(at(H, P), t).
checked_state_m11_do_unload_truck_0(in(C, T), t) :- m11_do_unload_truck(do_unload_truck(C, S, P, T, ID), H, t), in_state(in(C, T), t).
checked_state_m11_do_unload_truck_1(at(T, P), t) :- m11_do_unload_truck(do_unload_truck(C, S, P, T, ID), H, t), in_state(at(T, P), t).
checked_state_m11_do_unload_truck_2(at(H, P), t) :- m11_do_unload_truck(do_unload_truck(C, S, P, T, ID), H, t), in_state(at(H, P), t).
checked_state_m11_do_unload_truck_3(at(S, P), t) :- m11_do_unload_truck(do_unload_truck(C, S, P, T, ID), H, t), in_state(at(S, P), t).
checked_state_m_drive_wrapper_0(at(X, Y), t) :- m_drive_wrapper(drive_wrapper(X, Y, Z, ID), t), in_state(at(X, Y), t).
checked_state_m_lift_wrapper_0(at(X, P), t) :- m_lift_wrapper(lift_wrapper(X, Y, Z, P, ID), t), in_state(at(X, P), t).
checked_state_m_lift_wrapper_1(available(X), t) :- m_lift_wrapper(lift_wrapper(X, Y, Z, P, ID), t), in_state(available(X), t).
checked_state_m_lift_wrapper_2(at(Y, P), t) :- m_lift_wrapper(lift_wrapper(X, Y, Z, P, ID), t), in_state(at(Y, P), t).
checked_state_m_lift_wrapper_3(on(Y, Z), t) :- m_lift_wrapper(lift_wrapper(X, Y, Z, P, ID), t), in_state(on(Y, Z), t).
checked_state_m_lift_wrapper_4(clear(Y), t) :- m_lift_wrapper(lift_wrapper(X, Y, Z, P, ID), t), in_state(clear(Y), t).
checked_state_m_drop_wrapper_0(at(X, P), t) :- m_drop_wrapper(drop_wrapper(X, Y, Z, P, ID), t), in_state(at(X, P), t).
checked_state_m_drop_wrapper_1(at(Z, P), t) :- m_drop_wrapper(drop_wrapper(X, Y, Z, P, ID), t), in_state(at(Z, P), t).
checked_state_m_drop_wrapper_2(clear(Z), t) :- m_drop_wrapper(drop_wrapper(X, Y, Z, P, ID), t), in_state(clear(Z), t).
checked_state_m_drop_wrapper_3(lifting(X, Y), t) :- m_drop_wrapper(drop_wrapper(X, Y, Z, P, ID), t), in_state(lifting(X, Y), t).
checked_state_m_load_wrapper_0(at(X, P), t) :- m_load_wrapper(load_wrapper(X, Y, Z, P, ID), t), in_state(at(X, P), t).
checked_state_m_load_wrapper_1(at(Z, P), t) :- m_load_wrapper(load_wrapper(X, Y, Z, P, ID), t), in_state(at(Z, P), t).
checked_state_m_load_wrapper_2(lifting(X, Y), t) :- m_load_wrapper(load_wrapper(X, Y, Z, P, ID), t), in_state(lifting(X, Y), t).
checked_state_m_unload_wrapper_0(at(X, P), t) :- m_unload_wrapper(unload_wrapper(X, Y, Z, P, ID), t), in_state(at(X, P), t).
checked_state_m_unload_wrapper_1(at(Z, P), t) :- m_unload_wrapper(unload_wrapper(X, Y, Z, P, ID), t), in_state(at(Z, P), t).
checked_state_m_unload_wrapper_2(available(X), t) :- m_unload_wrapper(unload_wrapper(X, Y, Z, P, ID), t), in_state(available(X), t).
checked_state_m_unload_wrapper_3(in(Y, Z), t) :- m_unload_wrapper(unload_wrapper(X, Y, Z, P, ID), t), in_state(in(Y, Z), t).

% Subtask rules

taskTBA(nop(@id("m0_do_put_on", C, S2, 0, t)), t) :- time(t), m0_do_put_on(do_put_on(C, S2, ID), t), checked_state_m0_do_put_on_0(on(C, S2), t).

taskTBA(do_clear(C, P, @id("m1_do_put_on", C, S2, P, H, 0, t)), t) :- time(t), surface(C), place(P), m1_do_put_on(do_put_on(C, S2, ID), P, H, t), checked_state_m1_do_put_on_0(at(C, P), t).
taskTBA(do_clear(S2, P, @id("m1_do_put_on", C, S2, P, H, 1, TT)), t) :- time(t), surface(S2), place(P), m1_do_put_on(do_put_on(C, S2, ID), P, H, TT), checked_state_m1_do_put_on_0(at(C, P), TT), causable(do_clear(C, P, @id("m1_do_put_on", C, S2, P, H, 0, TT)), TT, t), t >= TT.
taskTBA(do_lift_crate(C, P, H, @id("m1_do_put_on", C, S2, P, H, 2, TT)), t) :- time(t), crate(C), place(P), hoist(H), m1_do_put_on(do_put_on(C, S2, ID), P, H, TT), checked_state_m1_do_put_on_0(at(C, P), TT), causable(do_clear(S2, P, @id("m1_do_put_on", C, S2, P, H, 1, TT)), TT2, t), t >= TT2.
taskTBA(drop_wrapper(H, C, S2, P, @id("m1_do_put_on", C, S2, P, H, 3, TT)), t) :- time(t), hoist(H), crate(C), surface(S2), place(P), m1_do_put_on(do_put_on(C, S2, ID), P, H, TT), checked_state_m1_do_put_on_0(at(C, P), TT), causable(do_lift_crate(C, P, H, @id("m1_do_put_on", C, S2, P, H, 2, TT)), TT3, t), t >= TT3.

taskTBA(do_get_truck(T, P, @id("m2_do_put_on", C, S2, P, T, H, 0, t)), t) :- time(t), truck(T), place(P), m2_do_put_on(do_put_on(C, S2, ID), P, T, H, t), checked_state_m2_do_put_on_0(in(C, T), t).
taskTBA(do_clear(S2, P, @id("m2_do_put_on", C, S2, P, T, H, 1, TT)), t) :- time(t), surface(S2), place(P), m2_do_put_on(do_put_on(C, S2, ID), P, T, H, TT), checked_state_m2_do_put_on_0(in(C, T), TT), causable(do_get_truck(T, P, @id("m2_do_put_on", C, S2, P, T, H, 0, TT)), TT, t), t >= TT.
taskTBA(unload_wrapper(H, C, T, P, @id("m2_do_put_on", C, S2, P, T, H, 2, TT)), t) :- time(t), hoist(H), crate(C), truck(T), place(P), m2_do_put_on(do_put_on(C, S2, ID), P, T, H, TT), checked_state_m2_do_put_on_0(in(C, T), TT), causable(do_clear(S2, P, @id("m2_do_put_on", C, S2, P, T, H, 1, TT)), TT2, t), t >= TT2.
taskTBA(drop_wrapper(H, C, S2, P, @id("m2_do_put_on", C, S2, P, T, H, 3, TT)), t) :- time(t), hoist(H), crate(C), surface(S2), place(P), m2_do_put_on(do_put_on(C, S2, ID), P, T, H, TT), checked_state_m2_do_put_on_0(in(C, T), TT), causable(unload_wrapper(H, C, T, P, @id("m2_do_put_on", C, S2, P, T, H, 2, TT)), TT3, t), t >= TT3.

taskTBA(do_load_truck(C, S1, P1, T, @id("m3_do_put_on", C, S2, S1, P1, T, P2, 0, t)), t) :- time(t), crate(C), surface(S1), place(P1), truck(T), m3_do_put_on(do_put_on(C, S2, ID), S1, P1, T, P2, t), checked_state_m3_do_put_on_typing(C, S2, S1, P1, T, P2, t).
taskTBA(drive_wrapper(T, P1, P2, @id("m3_do_put_on", C, S2, S1, P1, T, P2, 1, TT)), t) :- time(t), truck(T), place(P1), place(P2), m3_do_put_on(do_put_on(C, S2, ID), S1, P1, T, P2, TT), checked_state_m3_do_put_on_typing(C, S2, S1, P1, T, P2, TT), causable(do_load_truck(C, S1, P1, T, @id("m3_do_put_on", C, S2, S1, P1, T, P2, 0, TT)), TT, t), t >= TT.
taskTBA(do_unload_truck(C, S2, P2, T, @id("m3_do_put_on", C, S2, S1, P1, T, P2, 2, TT)), t) :- time(t), crate(C), surface(S2), place(P2), truck(T), m3_do_put_on(do_put_on(C, S2, ID), S1, P1, T, P2, TT), checked_state_m3_do_put_on_typing(C, S2, S1, P1, T, P2, TT), causable(drive_wrapper(T, P1, P2, @id("m3_do_put_on", C, S2, S1, P1, T, P2, 1, TT)), TT2, t), t >= TT2.

taskTBA(nop(@id("m4_do_clear", S1, P1, 0, t)), t) :- time(t), m4_do_clear(do_clear(S1, P1, ID), t), checked_state_m4_do_clear_0(clear(S1), t), checked_state_m4_do_clear_1(at(S1, P1), t).

taskTBA(do_clear(C, P1, @id("m5_do_clear", S1, P1, C, T, H1, 0, t)), t) :- time(t), surface(C), place(P1), m5_do_clear(do_clear(S1, P1, ID), C, T, H1, t), checked_state_m5_do_clear_0(clear(S1), t), checked_state_m5_do_clear_1(on(C, S1), t), checked_state_m5_do_clear_2(at(S1, P1), t), checked_state_m5_do_clear_3(at(H1, P1), t).
taskTBA(lift_wrapper(H1, C, S1, P1, @id("m5_do_clear", S1, P1, C, T, H1, 1, TT)), t) :- time(t), hoist(H1), crate(C), surface(S1), place(P1), m5_do_clear(do_clear(S1, P1, ID), C, T, H1, TT), checked_state_m5_do_clear_0(clear(S1), TT), checked_state_m5_do_clear_1(on(C, S1), TT), checked_state_m5_do_clear_2(at(S1, P1), TT), checked_state_m5_do_clear_3(at(H1, P1), TT), causable(do_clear(C, P1, @id("m5_do_clear", S1, P1, C, T, H1, 0, TT)), TT, t), t >= TT.
taskTBA(do_get_truck(T, P1, @id("m5_do_clear", S1, P1, C, T, H1, 2, TT)), t) :- time(t), truck(T), place(P1), m5_do_clear(do_clear(S1, P1, ID), C, T, H1, TT), checked_state_m5_do_clear_0(clear(S1), TT), checked_state_m5_do_clear_1(on(C, S1), TT), checked_state_m5_do_clear_2(at(S1, P1), TT), checked_state_m5_do_clear_3(at(H1, P1), TT), causable(lift_wrapper(H1, C, S1, P1, @id("m5_do_clear", S1, P1, C, T, H1, 1, TT)), TT2, t), t >= TT2.
taskTBA(load_wrapper(H1, C, T, P1, @id("m5_do_clear", S1, P1, C, T, H1, 3, TT)), t) :- time(t), hoist(H1), crate(C), truck(T), place(P1), m5_do_clear(do_clear(S1, P1, ID), C, T, H1, TT), checked_state_m5_do_clear_0(clear(S1), TT), checked_state_m5_do_clear_1(on(C, S1), TT), checked_state_m5_do_clear_2(at(S1, P1), TT), checked_state_m5_do_clear_3(at(H1, P1), TT), causable(do_get_truck(T, P1, @id("m5_do_clear", S1, P1, C, T, H1, 2, TT)), TT3, t), t >= TT3.

taskTBA(nop(@id("m6_do_get_truck", T, P1, 0, t)), t) :- time(t), m6_do_get_truck(do_get_truck(T, P1, ID), t), checked_state_m6_do_get_truck_0(at(T, P1), t).

taskTBA(drive_wrapper(T, P2, P1, @id("m7_do_get_truck", T, P1, P2, 0, t)), t) :- time(t), truck(T), place(P2), place(P1), m7_do_get_truck(do_get_truck(T, P1, ID), P2, t), checked_state_m7_do_get_truck_0(at(T, P1), t).

taskTBA(do_get_truck(T, P, @id("m8_do_lift_crate", C, P, H, T, 0, t)), t) :- time(t), truck(T), place(P), m8_do_lift_crate(do_lift_crate(C, P, H, ID), T, t), checked_state_m8_do_lift_crate_0(in(C, T), t), checked_state_m8_do_lift_crate_1(at(H, P), t).
taskTBA(unload_wrapper(H, C, T, P, @id("m8_do_lift_crate", C, P, H, T, 1, TT)), t) :- time(t), hoist(H), crate(C), truck(T), place(P), m8_do_lift_crate(do_lift_crate(C, P, H, ID), T, TT), checked_state_m8_do_lift_crate_0(in(C, T), TT), checked_state_m8_do_lift_crate_1(at(H, P), TT), causable(do_get_truck(T, P, @id("m8_do_lift_crate", C, P, H, T, 0, TT)), TT, t), t >= TT.

taskTBA(lift_wrapper(H, C, S, P, @id("m9_do_lift_crate", C, P, H, S, 0, t)), t) :- time(t), hoist(H), crate(C), surface(S), place(P), m9_do_lift_crate(do_lift_crate(C, P, H, ID), S, t), checked_state_m9_do_lift_crate_0(on(C, S), t), checked_state_m9_do_lift_crate_1(at(C, P), t), checked_state_m9_do_lift_crate_2(at(S, P), t), checked_state_m9_do_lift_crate_3(at(H, P), t).

taskTBA(do_get_truck(T, P, @id("m10_do_load_truck", C, S, P, T, H, 0, t)), t) :- time(t), truck(T), place(P), m10_do_load_truck(do_load_truck(C, S, P, T, ID), H, t), checked_state_m10_do_load_truck_0(at(C, P), t), checked_state_m10_do_load_truck_1(at(S, P), t), checked_state_m10_do_load_truck_2(on(C, S), t), checked_state_m10_do_load_truck_3(at(H, P), t).
taskTBA(do_clear(C, P, @id("m10_do_load_truck", C, S, P, T, H, 1, TT)), t) :- time(t), surface(C), place(P), m10_do_load_truck(do_load_truck(C, S, P, T, ID), H, TT), checked_state_m10_do_load_truck_0(at(C, P), TT), checked_state_m10_do_load_truck_1(at(S, P), TT), checked_state_m10_do_load_truck_2(on(C, S), TT), checked_state_m10_do_load_truck_3(at(H, P), TT), causable(do_get_truck(T, P, @id("m10_do_load_truck", C, S, P, T, H, 0, TT)), TT, t), t >= TT.
taskTBA(lift_wrapper(H, C, S, P, @id("m10_do_load_truck", C, S, P, T, H, 2, TT)), t) :- time(t), hoist(H), crate(C), surface(S), place(P), m10_do_load_truck(do_load_truck(C, S, P, T, ID), H, TT), checked_state_m10_do_load_truck_0(at(C, P), TT), checked_state_m10_do_load_truck_1(at(S, P), TT), checked_state_m10_do_load_truck_2(on(C, S), TT), checked_state_m10_do_load_truck_3(at(H, P), TT), causable(do_clear(C, P, @id("m10_do_load_truck", C, S, P, T, H, 1, TT)), TT2, t), t >= TT2.
taskTBA(load_wrapper(H, C, T, P, @id("m10_do_load_truck", C, S, P, T, H, 3, TT)), t) :- time(t), hoist(H), crate(C), truck(T), place(P), m10_do_load_truck(do_load_truck(C, S, P, T, ID), H, TT), checked_state_m10_do_load_truck_0(at(C, P), TT), checked_state_m10_do_load_truck_1(at(S, P), TT), checked_state_m10_do_load_truck_2(on(C, S), TT), checked_state_m10_do_load_truck_3(at(H, P), TT), causable(lift_wrapper(H, C, S, P, @id("m10_do_load_truck", C, S, P, T, H, 2, TT)), TT3, t), t >= TT3.

taskTBA(do_clear(S, P, @id("m11_do_unload_truck", C, S, P, T, H, 0, t)), t) :- time(t), surface(S), place(P), m11_do_unload_truck(do_unload_truck(C, S, P, T, ID), H, t), checked_state_m11_do_unload_truck_0(in(C, T), t), checked_state_m11_do_unload_truck_1(at(T, P), t), checked_state_m11_do_unload_truck_2(at(H, P), t), checked_state_m11_do_unload_truck_3(at(S, P), t).
taskTBA(unload_wrapper(H, C, T, P, @id("m11_do_unload_truck", C, S, P, T, H, 1, TT)), t) :- time(t), hoist(H), crate(C), truck(T), place(P), m11_do_unload_truck(do_unload_truck(C, S, P, T, ID), H, TT), checked_state_m11_do_unload_truck_0(in(C, T), TT), checked_state_m11_do_unload_truck_1(at(T, P), TT), checked_state_m11_do_unload_truck_2(at(H, P), TT), checked_state_m11_do_unload_truck_3(at(S, P), TT), causable(do_clear(S, P, @id("m11_do_unload_truck", C, S, P, T, H, 0, TT)), TT, t), t >= TT.
taskTBA(drop_wrapper(H, C, S, P, @id("m11_do_unload_truck", C, S, P, T, H, 2, TT)), t) :- time(t), hoist(H), crate(C), surface(S), place(P), m11_do_unload_truck(do_unload_truck(C, S, P, T, ID), H, TT), checked_state_m11_do_unload_truck_0(in(C, T), TT), checked_state_m11_do_unload_truck_1(at(T, P), TT), checked_state_m11_do_unload_truck_2(at(H, P), TT), checked_state_m11_do_unload_truck_3(at(S, P), TT), causable(unload_wrapper(H, C, T, P, @id("m11_do_unload_truck", C, S, P, T, H, 1, TT)), TT2, t), t >= TT2.

taskTBA(drive(X, Y, Z, @id("m_drive_wrapper", X, Y, Z, 0, t)), t) :- time(t), truck(X), place(Y), place(Z), m_drive_wrapper(drive_wrapper(X, Y, Z, ID), t), checked_state_m_drive_wrapper_0(at(X, Y), t).

taskTBA(lift(X, Y, Z, P, @id("m_lift_wrapper", X, Y, Z, P, 0, t)), t) :- time(t), hoist(X), crate(Y), surface(Z), place(P), m_lift_wrapper(lift_wrapper(X, Y, Z, P, ID), t), checked_state_m_lift_wrapper_0(at(X, P), t), checked_state_m_lift_wrapper_1(available(X), t), checked_state_m_lift_wrapper_2(at(Y, P), t), checked_state_m_lift_wrapper_3(on(Y, Z), t), checked_state_m_lift_wrapper_4(clear(Y), t).

taskTBA(drop(X, Y, Z, P, @id("m_drop_wrapper", X, Y, Z, P, 0, t)), t) :- time(t), hoist(X), crate(Y), surface(Z), place(P), m_drop_wrapper(drop_wrapper(X, Y, Z, P, ID), t), checked_state_m_drop_wrapper_0(at(X, P), t), checked_state_m_drop_wrapper_1(at(Z, P), t), checked_state_m_drop_wrapper_2(clear(Z), t), checked_state_m_drop_wrapper_3(lifting(X, Y), t).

taskTBA(load(X, Y, Z, P, @id("m_load_wrapper", X, Y, Z, P, 0, t)), t) :- time(t), hoist(X), crate(Y), truck(Z), place(P), m_load_wrapper(load_wrapper(X, Y, Z, P, ID), t), checked_state_m_load_wrapper_0(at(X, P), t), checked_state_m_load_wrapper_1(at(Z, P), t), checked_state_m_load_wrapper_2(lifting(X, Y), t).

taskTBA(unload(X, Y, Z, P, @id("m_unload_wrapper", X, Y, Z, P, 0, t)), t) :- time(t), hoist(X), crate(Y), truck(Z), place(P), m_unload_wrapper(unload_wrapper(X, Y, Z, P, ID), t), checked_state_m_unload_wrapper_0(at(X, P), t), checked_state_m_unload_wrapper_1(at(Z, P), t), checked_state_m_unload_wrapper_2(available(X), t), checked_state_m_unload_wrapper_3(in(Y, Z), t).

% Causable rules for compound tasks

causable(do_put_on(C, S2, ID), TT, t) :- crate(C), surface(S2), m0_do_put_on(do_put_on(C, S2, ID), TT), checked_state_m0_do_put_on_0(on(C, S2), TT), causable(nop(@id("m0_do_put_on", C, S2, 0, TT)), TT, t), t >= TT.
causable(do_put_on(C, S2, ID), TT, t) :- crate(C), surface(S2), place(P), hoist(H), m1_do_put_on(do_put_on(C, S2, ID), P, H, TT), checked_state_m1_do_put_on_0(at(C, P), TT), causable(drop_wrapper(H, C, S2, P, @id("m1_do_put_on", C, S2, P, H, 3, TT)), TT4, t), t >= TT4.
causable(do_put_on(C, S2, ID), TT, t) :- crate(C), surface(S2), place(P), truck(T), hoist(H), m2_do_put_on(do_put_on(C, S2, ID), P, T, H, TT), checked_state_m2_do_put_on_0(in(C, T), TT), causable(drop_wrapper(H, C, S2, P, @id("m2_do_put_on", C, S2, P, T, H, 3, TT)), TT4, t), t >= TT4.
causable(do_put_on(C, S2, ID), TT, t) :- crate(C), surface(S2), surface(S1), place(P1), truck(T), place(P2), m3_do_put_on(do_put_on(C, S2, ID), S1, P1, T, P2, TT), checked_state_m3_do_put_on_typing(C, S2, S1, P1, T, P2, TT), causable(do_unload_truck(C, S2, P2, T, @id("m3_do_put_on", C, S2, S1, P1, T, P2, 2, TT)), TT3, t), t >= TT3.

causable(do_clear(S1, P1, ID), TT, t) :- surface(S1), place(P1), m4_do_clear(do_clear(S1, P1, ID), TT), checked_state_m4_do_clear_0(clear(S1), TT), checked_state_m4_do_clear_1(at(S1, P1), TT), causable(nop(@id("m4_do_clear", S1, P1, 0, TT)), TT, t), t >= TT.
causable(do_clear(S1, P1, ID), TT, t) :- surface(S1), place(P1), crate(C), truck(T), hoist(H1), m5_do_clear(do_clear(S1, P1, ID), C, T, H1, TT), checked_state_m5_do_clear_0(clear(S1), TT), checked_state_m5_do_clear_1(on(C, S1), TT), checked_state_m5_do_clear_2(at(S1, P1), TT), checked_state_m5_do_clear_3(at(H1, P1), TT), causable(load_wrapper(H1, C, T, P1, @id("m5_do_clear", S1, P1, C, T, H1, 3, TT)), TT4, t), t >= TT4.

causable(do_get_truck(T, P1, ID), TT, t) :- truck(T), place(P1), m6_do_get_truck(do_get_truck(T, P1, ID), TT), checked_state_m6_do_get_truck_0(at(T, P1), TT), causable(nop(@id("m6_do_get_truck", T, P1, 0, TT)), TT, t), t >= TT.
causable(do_get_truck(T, P1, ID), TT, t) :- truck(T), place(P1), place(P2), m7_do_get_truck(do_get_truck(T, P1, ID), P2, TT), checked_state_m7_do_get_truck_0(at(T, P1), TT), causable(drive_wrapper(T, P2, P1, @id("m7_do_get_truck", T, P1, P2, 0, TT)), TT, t), t >= TT.

causable(do_lift_crate(C, P, H, ID), TT, t) :- crate(C), place(P), hoist(H), truck(T), m8_do_lift_crate(do_lift_crate(C, P, H, ID), T, TT), checked_state_m8_do_lift_crate_0(in(C, T), TT), checked_state_m8_do_lift_crate_1(at(H, P), TT), causable(unload_wrapper(H, C, T, P, @id("m8_do_lift_crate", C, P, H, T, 1, TT)), TT2, t), t >= TT2.
causable(do_lift_crate(C, P, H, ID), TT, t) :- crate(C), place(P), hoist(H), surface(S), m9_do_lift_crate(do_lift_crate(C, P, H, ID), S, TT), checked_state_m9_do_lift_crate_0(on(C, S), TT), checked_state_m9_do_lift_crate_1(at(C, P), TT), checked_state_m9_do_lift_crate_2(at(S, P), TT), checked_state_m9_do_lift_crate_3(at(H, P), TT), causable(lift_wrapper(H, C, S, P, @id("m9_do_lift_crate", C, P, H, S, 0, TT)), TT, t), t >= TT.

causable(do_load_truck(C, S, P, T, ID), TT, t) :- crate(C), surface(S), place(P), truck(T), hoist(H), m10_do_load_truck(do_load_truck(C, S, P, T, ID), H, TT), checked_state_m10_do_load_truck_0(at(C, P), TT), checked_state_m10_do_load_truck_1(at(S, P), TT), checked_state_m10_do_load_truck_2(on(C, S), TT), checked_state_m10_do_load_truck_3(at(H, P), TT), causable(load_wrapper(H, C, T, P, @id("m10_do_load_truck", C, S, P, T, H, 3, TT)), TT4, t), t >= TT4.

causable(do_unload_truck(C, S, P, T, ID), TT, t) :- crate(C), surface(S), place(P), truck(T), hoist(H), m11_do_unload_truck(do_unload_truck(C, S, P, T, ID), H, TT), checked_state_m11_do_unload_truck_0(in(C, T), TT), checked_state_m11_do_unload_truck_1(at(T, P), TT), checked_state_m11_do_unload_truck_2(at(H, P), TT), checked_state_m11_do_unload_truck_3(at(S, P), TT), causable(drop_wrapper(H, C, S, P, @id("m11_do_unload_truck", C, S, P, T, H, 2, TT)), TT3, t), t >= TT3.

causable(drive_wrapper(X, Y, Z, ID), TT, t) :- truck(X), place(Y), place(Z), m_drive_wrapper(drive_wrapper(X, Y, Z, ID), TT), checked_state_m_drive_wrapper_0(at(X, Y), TT), causable(drive(X, Y, Z, @id("m_drive_wrapper", X, Y, Z, 0, TT)), TT, t), t >= TT.

causable(lift_wrapper(X, Y, Z, P, ID), TT, t) :- hoist(X), crate(Y), surface(Z), place(P), m_lift_wrapper(lift_wrapper(X, Y, Z, P, ID), TT), checked_state_m_lift_wrapper_0(at(X, P), TT), checked_state_m_lift_wrapper_1(available(X), TT), checked_state_m_lift_wrapper_2(at(Y, P), TT), checked_state_m_lift_wrapper_3(on(Y, Z), TT), checked_state_m_lift_wrapper_4(clear(Y), TT), causable(lift(X, Y, Z, P, @id("m_lift_wrapper", X, Y, Z, P, 0, TT)), TT, t), t >= TT.

causable(drop_wrapper(X, Y, Z, P, ID), TT, t) :- hoist(X), crate(Y), surface(Z), place(P), m_drop_wrapper(drop_wrapper(X, Y, Z, P, ID), TT), checked_state_m_drop_wrapper_0(at(X, P), TT), checked_state_m_drop_wrapper_1(at(Z, P), TT), checked_state_m_drop_wrapper_2(clear(Z), TT), checked_state_m_drop_wrapper_3(lifting(X, Y), TT), causable(drop(X, Y, Z, P, @id("m_drop_wrapper", X, Y, Z, P, 0, TT)), TT, t), t >= TT.

causable(load_wrapper(X, Y, Z, P, ID), TT, t) :- hoist(X), crate(Y), truck(Z), place(P), m_load_wrapper(load_wrapper(X, Y, Z, P, ID), TT), checked_state_m_load_wrapper_0(at(X, P), TT), checked_state_m_load_wrapper_1(at(Z, P), TT), checked_state_m_load_wrapper_2(lifting(X, Y), TT), causable(load(X, Y, Z, P, @id("m_load_wrapper", X, Y, Z, P, 0, TT)), TT, t), t >= TT.

causable(unload_wrapper(X, Y, Z, P, ID), TT, t) :- hoist(X), crate(Y), truck(Z), place(P), m_unload_wrapper(unload_wrapper(X, Y, Z, P, ID), TT), checked_state_m_unload_wrapper_0(at(X, P), TT), checked_state_m_unload_wrapper_1(at(Z, P), TT), checked_state_m_unload_wrapper_2(available(X), TT), checked_state_m_unload_wrapper_3(in(Y, Z), TT), causable(unload(X, Y, Z, P, @id("m_unload_wrapper", X, Y, Z, P, 0, TT)), TT, t), t >= TT.
