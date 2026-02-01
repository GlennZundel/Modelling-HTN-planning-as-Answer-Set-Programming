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

% Equality rules
in_state(equals(A, A), 0) :-car(A).
in_state(equals(A, A), 0) :-person(A).
in_state(equals(A, A), 0) :-place(A).

% Atom definitions
atom(at_tent(T, POS)) :- tent(T), place(POS).
atom(at_person(P, POS)) :- person(P), place(POS).
atom(at_car(CAR, POS)) :- car(CAR), place(POS).
atom(partners(CPL, P1, P2)) :- couple(CPL), person(P1), person(P2).
atom(up(T)) :- tent(T).
atom(down(T)) :- tent(T).
atom(walked(CPL, POS)) :- couple(CPL), place(POS).
atom(next(FROM, TO)) :- place(FROM), place(TO).

#program step(t).
causable(put_down(P, POS, T, ID), t-1, t) :- taskTBA(put_down(P, POS, T, ID), t-1), person(P), place(POS), tent(T).
in_state(down(T), t) :- taskTBA(put_down(P, POS, T, ID), t-1).
out_state(up(T), t) :- taskTBA(put_down(P, POS, T, ID), t-1).

causable(put_up(P, POS, T, ID), t-1, t) :- taskTBA(put_up(P, POS, T, ID), t-1), person(P), place(POS), tent(T).
in_state(up(T), t) :- taskTBA(put_up(P, POS, T, ID), t-1).
out_state(down(T), t) :- taskTBA(put_up(P, POS, T, ID), t-1).

causable(drive_passenger(P, FROM, TO, CAR, PAS, ID), t-1, t) :- taskTBA(drive_passenger(P, FROM, TO, CAR, PAS, ID), t-1), person(P), place(FROM), place(TO), car(CAR), person(PAS).
in_state(at_person(P, TO), t) :- taskTBA(drive_passenger(P, FROM, TO, CAR, PAS, ID), t-1).
out_state(at_person(P, FROM), t) :- taskTBA(drive_passenger(P, FROM, TO, CAR, PAS, ID), t-1).
in_state(at_car(CAR, TO), t) :- taskTBA(drive_passenger(P, FROM, TO, CAR, PAS, ID), t-1).
out_state(at_car(CAR, FROM), t) :- taskTBA(drive_passenger(P, FROM, TO, CAR, PAS, ID), t-1).
in_state(at_person(PAS, TO), t) :- taskTBA(drive_passenger(P, FROM, TO, CAR, PAS, ID), t-1).
out_state(at_person(PAS, FROM), t) :- taskTBA(drive_passenger(P, FROM, TO, CAR, PAS, ID), t-1).

causable(drive(P, FROM, TO, CAR, ID), t-1, t) :- taskTBA(drive(P, FROM, TO, CAR, ID), t-1), person(P), place(FROM), place(TO), car(CAR).
in_state(at_person(P, TO), t) :- taskTBA(drive(P, FROM, TO, CAR, ID), t-1).
out_state(at_person(P, FROM), t) :- taskTBA(drive(P, FROM, TO, CAR, ID), t-1).
in_state(at_car(CAR, TO), t) :- taskTBA(drive(P, FROM, TO, CAR, ID), t-1).
out_state(at_car(CAR, FROM), t) :- taskTBA(drive(P, FROM, TO, CAR, ID), t-1).

causable(drive_tent(P, FROM, TO, CAR, T, ID), t-1, t) :- taskTBA(drive_tent(P, FROM, TO, CAR, T, ID), t-1), person(P), place(FROM), place(TO), car(CAR), tent(T).
in_state(at_person(P, TO), t) :- taskTBA(drive_tent(P, FROM, TO, CAR, T, ID), t-1).
out_state(at_person(P, FROM), t) :- taskTBA(drive_tent(P, FROM, TO, CAR, T, ID), t-1).
in_state(at_car(CAR, TO), t) :- taskTBA(drive_tent(P, FROM, TO, CAR, T, ID), t-1).
out_state(at_car(CAR, FROM), t) :- taskTBA(drive_tent(P, FROM, TO, CAR, T, ID), t-1).
in_state(at_tent(T, TO), t) :- taskTBA(drive_tent(P, FROM, TO, CAR, T, ID), t-1).
out_state(at_tent(T, FROM), t) :- taskTBA(drive_tent(P, FROM, TO, CAR, T, ID), t-1).

causable(drive_tent_passenger(P, FROM, TO, CAR, T, PAS, ID), t-1, t) :- taskTBA(drive_tent_passenger(P, FROM, TO, CAR, T, PAS, ID), t-1), person(P), place(FROM), place(TO), car(CAR), tent(T), person(PAS).
in_state(at_person(P, TO), t) :- taskTBA(drive_tent_passenger(P, FROM, TO, CAR, T, PAS, ID), t-1).
out_state(at_person(P, FROM), t) :- taskTBA(drive_tent_passenger(P, FROM, TO, CAR, T, PAS, ID), t-1).
in_state(at_car(CAR, TO), t) :- taskTBA(drive_tent_passenger(P, FROM, TO, CAR, T, PAS, ID), t-1).
out_state(at_car(CAR, FROM), t) :- taskTBA(drive_tent_passenger(P, FROM, TO, CAR, T, PAS, ID), t-1).
in_state(at_tent(T, TO), t) :- taskTBA(drive_tent_passenger(P, FROM, TO, CAR, T, PAS, ID), t-1).
out_state(at_tent(T, FROM), t) :- taskTBA(drive_tent_passenger(P, FROM, TO, CAR, T, PAS, ID), t-1).
in_state(at_person(PAS, TO), t) :- taskTBA(drive_tent_passenger(P, FROM, TO, CAR, T, PAS, ID), t-1).
out_state(at_person(PAS, FROM), t) :- taskTBA(drive_tent_passenger(P, FROM, TO, CAR, T, PAS, ID), t-1).

causable(walk_together(T, TO, P1, FROM, P2, CPL, ID), t-1, t) :- taskTBA(walk_together(T, TO, P1, FROM, P2, CPL, ID), t-1), tent(T), place(TO), person(P1), place(FROM), person(P2), couple(CPL).
in_state(at_person(P1, TO), t) :- taskTBA(walk_together(T, TO, P1, FROM, P2, CPL, ID), t-1).
out_state(at_person(P1, FROM), t) :- taskTBA(walk_together(T, TO, P1, FROM, P2, CPL, ID), t-1).
in_state(at_person(P2, TO), t) :- taskTBA(walk_together(T, TO, P1, FROM, P2, CPL, ID), t-1).
out_state(at_person(P2, FROM), t) :- taskTBA(walk_together(T, TO, P1, FROM, P2, CPL, ID), t-1).
in_state(walked(CPL, TO), t) :- taskTBA(walk_together(T, TO, P1, FROM, P2, CPL, ID), t-1).
out_state(walked(CPL, FROM), t) :- taskTBA(walk_together(T, TO, P1, FROM, P2, CPL, ID), t-1).

causable(nop(ID), t-1, t) :- taskTBA(nop(ID), t-1).

% Method selection rules

1 { m0_trip_to1(trip_to1(CPL, TO, ID), FROM, P1, P2, t) : couple(CPL), place(TO), place(FROM), person(P1), person(P2) } 1 :- time(t), taskTBA(trip_to1(CPL, TO, ID), t).

1 { m1_trip_to2(trip_to2(CPL, FROM, TO, ID), t) : couple(CPL), place(FROM), place(TO); m2_trip_to2(trip_to2(CPL, FROM, TO, ID), MID, t) : couple(CPL), place(FROM), place(TO), place(MID); m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, t) : couple(CPL), place(FROM), place(TO), person(P1), car(CAR1), person(P2), car(CAR2), tent(T) } 1 :- time(t), taskTBA(trip_to2(CPL, FROM, TO, ID), t).

1 { m4_walk_everyone(walk_everyone(T, TO, FROM, ID), t) : tent(T), place(TO), place(FROM); m5_walk_everyone(walk_everyone(T, TO, FROM, ID), P1, P2, CPL, t) : tent(T), place(TO), place(FROM), person(P1), person(P2), couple(CPL) } 1 :- time(t), taskTBA(walk_everyone(T, TO, FROM, ID), t).

m6_prepare_trip(prepare_trip(START, ID), t) :- time(t), taskTBA(prepare_trip(START, ID), t), place(START).

1 { m7_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t) : place(START), person(P), place(LOC), car(CAR), tent(T); m8_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t) : place(START), person(P), place(LOC), car(CAR), tent(T); m9_bring_tent(bring_tent(START, ID), T, t) : place(START), tent(T); m10_bring_tent(bring_tent(START, ID), P, T, t) : place(START), person(P), tent(T) } 1 :- time(t), taskTBA(bring_tent(START, ID), t).

1 { m11_bring_cars(bring_cars(START, ID), CAR1, CAR2, t) : place(START), car(CAR1), car(CAR2); m12_bring_cars(bring_cars(START, ID), P2, LOC2, CAR2, t) : place(START), person(P2), place(LOC2), car(CAR2) } 1 :- time(t), taskTBA(bring_cars(START, ID), t).

1 { m13_go_hiking(go_hiking(CPL, TO, ID), FROM, P1, P2, t) : couple(CPL), place(TO), place(FROM), person(P1), person(P2) } 1 :- time(t), taskTBA(go_hiking(CPL, TO, ID), t).

1 { m14_everyone_go_hiking(everyone_go_hiking(TO, ID), FROM, CPL, P1, P2, t) : place(TO), place(FROM), couple(CPL), person(P1), person(P2) } 1 :- time(t), taskTBA(everyone_go_hiking(TO, ID), t).

m_put_down_wrapper(put_down_wrapper(P, POS, T, ID), t) :- time(t), taskTBA(put_down_wrapper(P, POS, T, ID), t), person(P), place(POS), tent(T).

m_put_up_wrapper(put_up_wrapper(P, POS, T, ID), t) :- time(t), taskTBA(put_up_wrapper(P, POS, T, ID), t), person(P), place(POS), tent(T).

m_drive_passenger_wrapper(drive_passenger_wrapper(P, FROM, TO, CAR, PAS, ID), t) :- time(t), taskTBA(drive_passenger_wrapper(P, FROM, TO, CAR, PAS, ID), t), person(P), place(FROM), place(TO), car(CAR), person(PAS).

m_drive_wrapper(drive_wrapper(P, FROM, TO, CAR, ID), t) :- time(t), taskTBA(drive_wrapper(P, FROM, TO, CAR, ID), t), person(P), place(FROM), place(TO), car(CAR).

m_drive_tent_wrapper(drive_tent_wrapper(P, FROM, TO, CAR, T, ID), t) :- time(t), taskTBA(drive_tent_wrapper(P, FROM, TO, CAR, T, ID), t), person(P), place(FROM), place(TO), car(CAR), tent(T).

m_drive_tent_passenger_wrapper(drive_tent_passenger_wrapper(P, FROM, TO, CAR, T, PAS, ID), t) :- time(t), taskTBA(drive_tent_passenger_wrapper(P, FROM, TO, CAR, T, PAS, ID), t), person(P), place(FROM), place(TO), car(CAR), tent(T), person(PAS).

m_walk_together_wrapper(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, ID), t) :- time(t), taskTBA(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, ID), t), tent(T), place(TO), person(P1), place(FROM), person(P2), couple(CPL).

% Checked State rules

checked_state_m0_trip_to1_0(partners(CPL, P1, P2), t) :- m0_trip_to1(trip_to1(CPL, TO, ID), FROM, P1, P2, t), in_state(partners(CPL, P1, P2), t).
checked_state_m0_trip_to1_1(at_person(P1, FROM), t) :- m0_trip_to1(trip_to1(CPL, TO, ID), FROM, P1, P2, t), in_state(at_person(P1, FROM), t).
checked_state_m0_trip_to1_2(at_person(P2, FROM), t) :- m0_trip_to1(trip_to1(CPL, TO, ID), FROM, P1, P2, t), in_state(at_person(P2, FROM), t).
checked_state_m1_trip_to2_0(equals(FROM, TO), t) :- m1_trip_to2(trip_to2(CPL, FROM, TO, ID), t), in_state(equals(FROM, TO), t).
checked_state_m2_trip_to2_0(next(FROM, MID), t) :- m2_trip_to2(trip_to2(CPL, FROM, TO, ID), MID, t), in_state(next(FROM, MID), t).
checked_state_m3_trip_to2_0(next(FROM, TO), t) :- m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, t), in_state(next(FROM, TO), t).
checked_state_m3_trip_to2_1(partners(CPL, P1, P2), t) :- m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, t), in_state(partners(CPL, P1, P2), t).
checked_state_m3_trip_to2_2(at_person(P1, FROM), t) :- m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, t), in_state(at_person(P1, FROM), t).
checked_state_m3_trip_to2_3(at_person(P2, FROM), t) :- m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, t), in_state(at_person(P2, FROM), t).
checked_state_m3_trip_to2_4(at_car(CAR1, FROM), t) :- m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, t), in_state(at_car(CAR1, FROM), t).
checked_state_m3_trip_to2_5(at_car(CAR2, FROM), t) :- m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, t), in_state(at_car(CAR2, FROM), t).
checked_state_m3_trip_to2_6(at_tent(T, FROM), t) :- m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, t), in_state(at_tent(T, FROM), t).
checked_state_m4_walk_everyone_typing(T, TO, FROM, t) :- m4_walk_everyone(walk_everyone(T, TO, FROM, ID), t).
checked_state_m5_walk_everyone_0(next(FROM, TO), t) :- m5_walk_everyone(walk_everyone(T, TO, FROM, ID), P1, P2, CPL, t), in_state(next(FROM, TO), t).
checked_state_m5_walk_everyone_1(partners(CPL, P1, P2), t) :- m5_walk_everyone(walk_everyone(T, TO, FROM, ID), P1, P2, CPL, t), in_state(partners(CPL, P1, P2), t).
checked_state_m5_walk_everyone_2(at_person(P1, FROM), t) :- m5_walk_everyone(walk_everyone(T, TO, FROM, ID), P1, P2, CPL, t), in_state(at_person(P1, FROM), t).
checked_state_m5_walk_everyone_3(at_person(P2, FROM), t) :- m5_walk_everyone(walk_everyone(T, TO, FROM, ID), P1, P2, CPL, t), in_state(at_person(P2, FROM), t).
checked_state_m6_prepare_trip_typing(START, t) :- m6_prepare_trip(prepare_trip(START, ID), t).
checked_state_m7_bring_tent_0(at_tent(T, LOC), t) :- m7_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t), in_state(at_tent(T, LOC), t).
checked_state_m7_bring_tent_1(at_person(P, LOC), t) :- m7_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t), in_state(at_person(P, LOC), t).
checked_state_m7_bring_tent_2(at_car(CAR, LOC), t) :- m7_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t), in_state(at_car(CAR, LOC), t).
checked_state_m7_bring_tent_3(equals(LOC, START), t) :- m7_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t), not in_state(equals(LOC, START), t).
checked_state_m7_bring_tent_4(down(T), t) :- m7_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t), in_state(down(T), t).
checked_state_m8_bring_tent_0(at_tent(T, LOC), t) :- m8_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t), in_state(at_tent(T, LOC), t).
checked_state_m8_bring_tent_1(at_person(P, LOC), t) :- m8_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t), in_state(at_person(P, LOC), t).
checked_state_m8_bring_tent_2(at_car(CAR, LOC), t) :- m8_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t), in_state(at_car(CAR, LOC), t).
checked_state_m8_bring_tent_3(equals(LOC, START), t) :- m8_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t), not in_state(equals(LOC, START), t).
checked_state_m8_bring_tent_4(up(T), t) :- m8_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t), in_state(up(T), t).
checked_state_m9_bring_tent_0(at_tent(T, START), t) :- m9_bring_tent(bring_tent(START, ID), T, t), in_state(at_tent(T, START), t).
checked_state_m9_bring_tent_1(down(T), t) :- m9_bring_tent(bring_tent(START, ID), T, t), in_state(down(T), t).
checked_state_m10_bring_tent_0(at_tent(T, START), t) :- m10_bring_tent(bring_tent(START, ID), P, T, t), in_state(at_tent(T, START), t).
checked_state_m10_bring_tent_1(at_person(P, START), t) :- m10_bring_tent(bring_tent(START, ID), P, T, t), in_state(at_person(P, START), t).
checked_state_m10_bring_tent_2(up(T), t) :- m10_bring_tent(bring_tent(START, ID), P, T, t), in_state(up(T), t).
checked_state_m11_bring_cars_0(at_car(CAR1, START), t) :- m11_bring_cars(bring_cars(START, ID), CAR1, CAR2, t), in_state(at_car(CAR1, START), t).
checked_state_m11_bring_cars_1(at_car(CAR2, START), t) :- m11_bring_cars(bring_cars(START, ID), CAR1, CAR2, t), in_state(at_car(CAR2, START), t).
checked_state_m11_bring_cars_2(equals(CAR1, CAR2), t) :- m11_bring_cars(bring_cars(START, ID), CAR1, CAR2, t), not in_state(equals(CAR1, CAR2), t).
checked_state_m12_bring_cars_0(at_car(CAR2, LOC2), t) :- m12_bring_cars(bring_cars(START, ID), P2, LOC2, CAR2, t), in_state(at_car(CAR2, LOC2), t).
checked_state_m12_bring_cars_1(at_person(P2, LOC2), t) :- m12_bring_cars(bring_cars(START, ID), P2, LOC2, CAR2, t), in_state(at_person(P2, LOC2), t).
checked_state_m12_bring_cars_2(equals(START, LOC2), t) :- m12_bring_cars(bring_cars(START, ID), P2, LOC2, CAR2, t), not in_state(equals(START, LOC2), t).
checked_state_m13_go_hiking_0(partners(CPL, P1, P2), t) :- m13_go_hiking(go_hiking(CPL, TO, ID), FROM, P1, P2, t), in_state(partners(CPL, P1, P2), t).
checked_state_m13_go_hiking_1(at_person(P1, FROM), t) :- m13_go_hiking(go_hiking(CPL, TO, ID), FROM, P1, P2, t), in_state(at_person(P1, FROM), t).
checked_state_m13_go_hiking_2(at_person(P2, FROM), t) :- m13_go_hiking(go_hiking(CPL, TO, ID), FROM, P1, P2, t), in_state(at_person(P2, FROM), t).
checked_state_m13_go_hiking_3(equals(P1, P2), t) :- m13_go_hiking(go_hiking(CPL, TO, ID), FROM, P1, P2, t), not in_state(equals(P1, P2), t).
checked_state_m14_everyone_go_hiking_0(partners(CPL, P1, P2), t) :- m14_everyone_go_hiking(everyone_go_hiking(TO, ID), FROM, CPL, P1, P2, t), in_state(partners(CPL, P1, P2), t).
checked_state_m14_everyone_go_hiking_1(at_person(P1, FROM), t) :- m14_everyone_go_hiking(everyone_go_hiking(TO, ID), FROM, CPL, P1, P2, t), in_state(at_person(P1, FROM), t).
checked_state_m14_everyone_go_hiking_2(at_person(P2, FROM), t) :- m14_everyone_go_hiking(everyone_go_hiking(TO, ID), FROM, CPL, P1, P2, t), in_state(at_person(P2, FROM), t).
checked_state_m14_everyone_go_hiking_3(equals(P1, P2), t) :- m14_everyone_go_hiking(everyone_go_hiking(TO, ID), FROM, CPL, P1, P2, t), not in_state(equals(P1, P2), t).
checked_state_m_put_down_wrapper_0(at_person(P, POS), t) :- m_put_down_wrapper(put_down_wrapper(P, POS, T, ID), t), in_state(at_person(P, POS), t).
checked_state_m_put_down_wrapper_1(at_tent(T, POS), t) :- m_put_down_wrapper(put_down_wrapper(P, POS, T, ID), t), in_state(at_tent(T, POS), t).
checked_state_m_put_down_wrapper_2(up(T), t) :- m_put_down_wrapper(put_down_wrapper(P, POS, T, ID), t), in_state(up(T), t).
checked_state_m_put_up_wrapper_0(at_person(P, POS), t) :- m_put_up_wrapper(put_up_wrapper(P, POS, T, ID), t), in_state(at_person(P, POS), t).
checked_state_m_put_up_wrapper_1(at_tent(T, POS), t) :- m_put_up_wrapper(put_up_wrapper(P, POS, T, ID), t), in_state(at_tent(T, POS), t).
checked_state_m_put_up_wrapper_2(down(T), t) :- m_put_up_wrapper(put_up_wrapper(P, POS, T, ID), t), in_state(down(T), t).
checked_state_m_drive_passenger_wrapper_0(at_person(P, FROM), t) :- m_drive_passenger_wrapper(drive_passenger_wrapper(P, FROM, TO, CAR, PAS, ID), t), in_state(at_person(P, FROM), t).
checked_state_m_drive_passenger_wrapper_1(at_car(CAR, FROM), t) :- m_drive_passenger_wrapper(drive_passenger_wrapper(P, FROM, TO, CAR, PAS, ID), t), in_state(at_car(CAR, FROM), t).
checked_state_m_drive_passenger_wrapper_2(at_person(PAS, FROM), t) :- m_drive_passenger_wrapper(drive_passenger_wrapper(P, FROM, TO, CAR, PAS, ID), t), in_state(at_person(PAS, FROM), t).
checked_state_m_drive_passenger_wrapper_3(equals(P, PAS), t) :- m_drive_passenger_wrapper(drive_passenger_wrapper(P, FROM, TO, CAR, PAS, ID), t), not in_state(equals(P, PAS), t).
checked_state_m_drive_wrapper_0(at_person(P, FROM), t) :- m_drive_wrapper(drive_wrapper(P, FROM, TO, CAR, ID), t), in_state(at_person(P, FROM), t).
checked_state_m_drive_wrapper_1(at_car(CAR, FROM), t) :- m_drive_wrapper(drive_wrapper(P, FROM, TO, CAR, ID), t), in_state(at_car(CAR, FROM), t).
checked_state_m_drive_tent_wrapper_0(at_person(P, FROM), t) :- m_drive_tent_wrapper(drive_tent_wrapper(P, FROM, TO, CAR, T, ID), t), in_state(at_person(P, FROM), t).
checked_state_m_drive_tent_wrapper_1(at_car(CAR, FROM), t) :- m_drive_tent_wrapper(drive_tent_wrapper(P, FROM, TO, CAR, T, ID), t), in_state(at_car(CAR, FROM), t).
checked_state_m_drive_tent_wrapper_2(at_tent(T, FROM), t) :- m_drive_tent_wrapper(drive_tent_wrapper(P, FROM, TO, CAR, T, ID), t), in_state(at_tent(T, FROM), t).
checked_state_m_drive_tent_wrapper_3(down(T), t) :- m_drive_tent_wrapper(drive_tent_wrapper(P, FROM, TO, CAR, T, ID), t), in_state(down(T), t).
checked_state_m_drive_tent_passenger_wrapper_0(at_person(P, FROM), t) :- m_drive_tent_passenger_wrapper(drive_tent_passenger_wrapper(P, FROM, TO, CAR, T, PAS, ID), t), in_state(at_person(P, FROM), t).
checked_state_m_drive_tent_passenger_wrapper_1(at_car(CAR, FROM), t) :- m_drive_tent_passenger_wrapper(drive_tent_passenger_wrapper(P, FROM, TO, CAR, T, PAS, ID), t), in_state(at_car(CAR, FROM), t).
checked_state_m_drive_tent_passenger_wrapper_2(at_tent(T, FROM), t) :- m_drive_tent_passenger_wrapper(drive_tent_passenger_wrapper(P, FROM, TO, CAR, T, PAS, ID), t), in_state(at_tent(T, FROM), t).
checked_state_m_drive_tent_passenger_wrapper_3(down(T), t) :- m_drive_tent_passenger_wrapper(drive_tent_passenger_wrapper(P, FROM, TO, CAR, T, PAS, ID), t), in_state(down(T), t).
checked_state_m_drive_tent_passenger_wrapper_4(at_person(PAS, FROM), t) :- m_drive_tent_passenger_wrapper(drive_tent_passenger_wrapper(P, FROM, TO, CAR, T, PAS, ID), t), in_state(at_person(PAS, FROM), t).
checked_state_m_drive_tent_passenger_wrapper_5(equals(P, PAS), t) :- m_drive_tent_passenger_wrapper(drive_tent_passenger_wrapper(P, FROM, TO, CAR, T, PAS, ID), t), not in_state(equals(P, PAS), t).
checked_state_m_walk_together_wrapper_0(at_tent(T, TO), t) :- m_walk_together_wrapper(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, ID), t), in_state(at_tent(T, TO), t).
checked_state_m_walk_together_wrapper_1(up(T), t) :- m_walk_together_wrapper(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, ID), t), in_state(up(T), t).
checked_state_m_walk_together_wrapper_2(at_person(P1, FROM), t) :- m_walk_together_wrapper(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, ID), t), in_state(at_person(P1, FROM), t).
checked_state_m_walk_together_wrapper_3(next(FROM, TO), t) :- m_walk_together_wrapper(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, ID), t), in_state(next(FROM, TO), t).
checked_state_m_walk_together_wrapper_4(at_person(P2, FROM), t) :- m_walk_together_wrapper(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, ID), t), in_state(at_person(P2, FROM), t).
checked_state_m_walk_together_wrapper_5(equals(P1, P2), t) :- m_walk_together_wrapper(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, ID), t), not in_state(equals(P1, P2), t).
checked_state_m_walk_together_wrapper_6(walked(CPL, FROM), t) :- m_walk_together_wrapper(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, ID), t), in_state(walked(CPL, FROM), t).
checked_state_m_walk_together_wrapper_7(partners(CPL, P1, P2), t) :- m_walk_together_wrapper(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, ID), t), in_state(partners(CPL, P1, P2), t).

% Subtask rules

taskTBA(trip_to2(CPL, FROM, TO, @id("m0_trip_to1", CPL, TO, FROM, P1, P2, 0, t)), t) :- time(t), couple(CPL), place(FROM), place(TO), m0_trip_to1(trip_to1(CPL, TO, ID), FROM, P1, P2, t), checked_state_m0_trip_to1_0(partners(CPL, P1, P2), t), checked_state_m0_trip_to1_1(at_person(P1, FROM), t), checked_state_m0_trip_to1_2(at_person(P2, FROM), t).

taskTBA(nop(@id("m1_trip_to2", CPL, FROM, TO, 0, t)), t) :- time(t), m1_trip_to2(trip_to2(CPL, FROM, TO, ID), t), checked_state_m1_trip_to2_0(equals(FROM, TO), t).

taskTBA(trip_to2(CPL, FROM, MID, @id("m2_trip_to2", CPL, FROM, TO, MID, 0, t)), t) :- time(t), couple(CPL), place(FROM), place(MID), m2_trip_to2(trip_to2(CPL, FROM, TO, ID), MID, t), checked_state_m2_trip_to2_0(next(FROM, MID), t).
taskTBA(trip_to2(CPL, MID, TO, @id("m2_trip_to2", CPL, FROM, TO, MID, 1, TT)), t) :- time(t), couple(CPL), place(MID), place(TO), m2_trip_to2(trip_to2(CPL, FROM, TO, ID), MID, TT), checked_state_m2_trip_to2_0(next(FROM, MID), TT), causable(trip_to2(CPL, FROM, MID, @id("m2_trip_to2", CPL, FROM, TO, MID, 0, TT)), TT, t), t >= TT.

taskTBA(drive_tent_wrapper(P1, FROM, TO, CAR1, T, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 0, t)), t) :- time(t), person(P1), place(FROM), place(TO), car(CAR1), tent(T), m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, t), checked_state_m3_trip_to2_0(next(FROM, TO), t), checked_state_m3_trip_to2_1(partners(CPL, P1, P2), t), checked_state_m3_trip_to2_2(at_person(P1, FROM), t), checked_state_m3_trip_to2_3(at_person(P2, FROM), t), checked_state_m3_trip_to2_4(at_car(CAR1, FROM), t), checked_state_m3_trip_to2_5(at_car(CAR2, FROM), t), checked_state_m3_trip_to2_6(at_tent(T, FROM), t).
taskTBA(drive_wrapper(P2, FROM, TO, CAR2, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 1, TT)), t) :- time(t), person(P2), place(FROM), place(TO), car(CAR2), m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, TT), checked_state_m3_trip_to2_0(next(FROM, TO), TT), checked_state_m3_trip_to2_1(partners(CPL, P1, P2), TT), checked_state_m3_trip_to2_2(at_person(P1, FROM), TT), checked_state_m3_trip_to2_3(at_person(P2, FROM), TT), checked_state_m3_trip_to2_4(at_car(CAR1, FROM), TT), checked_state_m3_trip_to2_5(at_car(CAR2, FROM), TT), checked_state_m3_trip_to2_6(at_tent(T, FROM), TT), causable(drive_tent_wrapper(P1, FROM, TO, CAR1, T, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 0, TT)), TT, t), t >= TT.
taskTBA(put_up_wrapper(P1, TO, T, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 2, TT)), t) :- time(t), person(P1), place(TO), tent(T), m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, TT), checked_state_m3_trip_to2_0(next(FROM, TO), TT), checked_state_m3_trip_to2_1(partners(CPL, P1, P2), TT), checked_state_m3_trip_to2_2(at_person(P1, FROM), TT), checked_state_m3_trip_to2_3(at_person(P2, FROM), TT), checked_state_m3_trip_to2_4(at_car(CAR1, FROM), TT), checked_state_m3_trip_to2_5(at_car(CAR2, FROM), TT), checked_state_m3_trip_to2_6(at_tent(T, FROM), TT), causable(drive_wrapper(P2, FROM, TO, CAR2, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 1, TT)), TT2, t), t >= TT2.
taskTBA(drive_passenger_wrapper(P2, TO, FROM, CAR2, P1, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 3, TT)), t) :- time(t), person(P2), place(TO), place(FROM), car(CAR2), person(P1), m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, TT), checked_state_m3_trip_to2_0(next(FROM, TO), TT), checked_state_m3_trip_to2_1(partners(CPL, P1, P2), TT), checked_state_m3_trip_to2_2(at_person(P1, FROM), TT), checked_state_m3_trip_to2_3(at_person(P2, FROM), TT), checked_state_m3_trip_to2_4(at_car(CAR1, FROM), TT), checked_state_m3_trip_to2_5(at_car(CAR2, FROM), TT), checked_state_m3_trip_to2_6(at_tent(T, FROM), TT), causable(put_up_wrapper(P1, TO, T, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 2, TT)), TT3, t), t >= TT3.
taskTBA(walk_everyone(T, TO, FROM, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 4, TT)), t) :- time(t), tent(T), place(TO), place(FROM), m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, TT), checked_state_m3_trip_to2_0(next(FROM, TO), TT), checked_state_m3_trip_to2_1(partners(CPL, P1, P2), TT), checked_state_m3_trip_to2_2(at_person(P1, FROM), TT), checked_state_m3_trip_to2_3(at_person(P2, FROM), TT), checked_state_m3_trip_to2_4(at_car(CAR1, FROM), TT), checked_state_m3_trip_to2_5(at_car(CAR2, FROM), TT), checked_state_m3_trip_to2_6(at_tent(T, FROM), TT), causable(drive_passenger_wrapper(P2, TO, FROM, CAR2, P1, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 3, TT)), TT4, t), t >= TT4.
taskTBA(put_down_wrapper(P2, TO, T, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 5, TT)), t) :- time(t), person(P2), place(TO), tent(T), m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, TT), checked_state_m3_trip_to2_0(next(FROM, TO), TT), checked_state_m3_trip_to2_1(partners(CPL, P1, P2), TT), checked_state_m3_trip_to2_2(at_person(P1, FROM), TT), checked_state_m3_trip_to2_3(at_person(P2, FROM), TT), checked_state_m3_trip_to2_4(at_car(CAR1, FROM), TT), checked_state_m3_trip_to2_5(at_car(CAR2, FROM), TT), checked_state_m3_trip_to2_6(at_tent(T, FROM), TT), causable(walk_everyone(T, TO, FROM, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 4, TT)), TT5, t), t >= TT5.
taskTBA(drive_passenger_wrapper(P1, TO, FROM, CAR1, P2, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 6, TT)), t) :- time(t), person(P1), place(TO), place(FROM), car(CAR1), person(P2), m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, TT), checked_state_m3_trip_to2_0(next(FROM, TO), TT), checked_state_m3_trip_to2_1(partners(CPL, P1, P2), TT), checked_state_m3_trip_to2_2(at_person(P1, FROM), TT), checked_state_m3_trip_to2_3(at_person(P2, FROM), TT), checked_state_m3_trip_to2_4(at_car(CAR1, FROM), TT), checked_state_m3_trip_to2_5(at_car(CAR2, FROM), TT), checked_state_m3_trip_to2_6(at_tent(T, FROM), TT), causable(put_down_wrapper(P2, TO, T, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 5, TT)), TT6, t), t >= TT6.
taskTBA(drive_wrapper(P1, FROM, TO, CAR1, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 7, TT)), t) :- time(t), person(P1), place(FROM), place(TO), car(CAR1), m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, TT), checked_state_m3_trip_to2_0(next(FROM, TO), TT), checked_state_m3_trip_to2_1(partners(CPL, P1, P2), TT), checked_state_m3_trip_to2_2(at_person(P1, FROM), TT), checked_state_m3_trip_to2_3(at_person(P2, FROM), TT), checked_state_m3_trip_to2_4(at_car(CAR1, FROM), TT), checked_state_m3_trip_to2_5(at_car(CAR2, FROM), TT), checked_state_m3_trip_to2_6(at_tent(T, FROM), TT), causable(drive_passenger_wrapper(P1, TO, FROM, CAR1, P2, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 6, TT)), TT7, t), t >= TT7.
taskTBA(drive_wrapper(P2, FROM, TO, CAR2, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 8, TT)), t) :- time(t), person(P2), place(FROM), place(TO), car(CAR2), m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, TT), checked_state_m3_trip_to2_0(next(FROM, TO), TT), checked_state_m3_trip_to2_1(partners(CPL, P1, P2), TT), checked_state_m3_trip_to2_2(at_person(P1, FROM), TT), checked_state_m3_trip_to2_3(at_person(P2, FROM), TT), checked_state_m3_trip_to2_4(at_car(CAR1, FROM), TT), checked_state_m3_trip_to2_5(at_car(CAR2, FROM), TT), checked_state_m3_trip_to2_6(at_tent(T, FROM), TT), causable(drive_wrapper(P1, FROM, TO, CAR1, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 7, TT)), TT8, t), t >= TT8.

taskTBA(nop(@id("m4_walk_everyone", T, TO, FROM, 0, t)), t) :- time(t), m4_walk_everyone(walk_everyone(T, TO, FROM, ID), t), checked_state_m4_walk_everyone_typing(T, TO, FROM, t).

taskTBA(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, @id("m5_walk_everyone", T, TO, FROM, P1, P2, CPL, 0, t)), t) :- time(t), tent(T), place(TO), person(P1), place(FROM), person(P2), couple(CPL), m5_walk_everyone(walk_everyone(T, TO, FROM, ID), P1, P2, CPL, t), checked_state_m5_walk_everyone_0(next(FROM, TO), t), checked_state_m5_walk_everyone_1(partners(CPL, P1, P2), t), checked_state_m5_walk_everyone_2(at_person(P1, FROM), t), checked_state_m5_walk_everyone_3(at_person(P2, FROM), t).
taskTBA(walk_everyone(T, TO, FROM, @id("m5_walk_everyone", T, TO, FROM, P1, P2, CPL, 1, TT)), t) :- time(t), tent(T), place(TO), place(FROM), m5_walk_everyone(walk_everyone(T, TO, FROM, ID), P1, P2, CPL, TT), checked_state_m5_walk_everyone_0(next(FROM, TO), TT), checked_state_m5_walk_everyone_1(partners(CPL, P1, P2), TT), checked_state_m5_walk_everyone_2(at_person(P1, FROM), TT), checked_state_m5_walk_everyone_3(at_person(P2, FROM), TT), causable(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, @id("m5_walk_everyone", T, TO, FROM, P1, P2, CPL, 0, TT)), TT, t), t >= TT.

taskTBA(bring_tent(START, @id("m6_prepare_trip", START, 0, t)), t) :- time(t), place(START), m6_prepare_trip(prepare_trip(START, ID), t), checked_state_m6_prepare_trip_typing(START, t).
taskTBA(bring_cars(START, @id("m6_prepare_trip", START, 1, TT)), t) :- time(t), place(START), m6_prepare_trip(prepare_trip(START, ID), TT), checked_state_m6_prepare_trip_typing(START, TT), causable(bring_tent(START, @id("m6_prepare_trip", START, 0, TT)), TT, t), t >= TT.

taskTBA(drive_tent_wrapper(P, LOC, START, CAR, T, @id("m7_bring_tent", START, P, LOC, CAR, T, 0, t)), t) :- time(t), person(P), place(LOC), place(START), car(CAR), tent(T), m7_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t), checked_state_m7_bring_tent_0(at_tent(T, LOC), t), checked_state_m7_bring_tent_1(at_person(P, LOC), t), checked_state_m7_bring_tent_2(at_car(CAR, LOC), t), checked_state_m7_bring_tent_3(equals(LOC, START), t), checked_state_m7_bring_tent_4(down(T), t).

taskTBA(put_down_wrapper(P, LOC, T, @id("m8_bring_tent", START, P, LOC, CAR, T, 0, t)), t) :- time(t), person(P), place(LOC), tent(T), m8_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, t), checked_state_m8_bring_tent_0(at_tent(T, LOC), t), checked_state_m8_bring_tent_1(at_person(P, LOC), t), checked_state_m8_bring_tent_2(at_car(CAR, LOC), t), checked_state_m8_bring_tent_3(equals(LOC, START), t), checked_state_m8_bring_tent_4(up(T), t).
taskTBA(drive_tent_wrapper(P, LOC, START, CAR, T, @id("m8_bring_tent", START, P, LOC, CAR, T, 1, TT)), t) :- time(t), person(P), place(LOC), place(START), car(CAR), tent(T), m8_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, TT), checked_state_m8_bring_tent_0(at_tent(T, LOC), TT), checked_state_m8_bring_tent_1(at_person(P, LOC), TT), checked_state_m8_bring_tent_2(at_car(CAR, LOC), TT), checked_state_m8_bring_tent_3(equals(LOC, START), TT), checked_state_m8_bring_tent_4(up(T), TT), causable(put_down_wrapper(P, LOC, T, @id("m8_bring_tent", START, P, LOC, CAR, T, 0, TT)), TT, t), t >= TT.

taskTBA(nop(@id("m9_bring_tent", START, T, 0, t)), t) :- time(t), m9_bring_tent(bring_tent(START, ID), T, t), checked_state_m9_bring_tent_0(at_tent(T, START), t), checked_state_m9_bring_tent_1(down(T), t).

taskTBA(put_down_wrapper(P, START, T, @id("m10_bring_tent", START, P, T, 0, t)), t) :- time(t), person(P), place(START), tent(T), m10_bring_tent(bring_tent(START, ID), P, T, t), checked_state_m10_bring_tent_0(at_tent(T, START), t), checked_state_m10_bring_tent_1(at_person(P, START), t), checked_state_m10_bring_tent_2(up(T), t).

taskTBA(nop(@id("m11_bring_cars", START, CAR1, CAR2, 0, t)), t) :- time(t), m11_bring_cars(bring_cars(START, ID), CAR1, CAR2, t), checked_state_m11_bring_cars_0(at_car(CAR1, START), t), checked_state_m11_bring_cars_1(at_car(CAR2, START), t), checked_state_m11_bring_cars_2(equals(CAR1, CAR2), t).

taskTBA(drive_wrapper(P2, LOC2, START, CAR2, @id("m12_bring_cars", START, P2, LOC2, CAR2, 0, t)), t) :- time(t), person(P2), place(LOC2), place(START), car(CAR2), m12_bring_cars(bring_cars(START, ID), P2, LOC2, CAR2, t), checked_state_m12_bring_cars_0(at_car(CAR2, LOC2), t), checked_state_m12_bring_cars_1(at_person(P2, LOC2), t), checked_state_m12_bring_cars_2(equals(START, LOC2), t).
taskTBA(bring_cars(START, @id("m12_bring_cars", START, P2, LOC2, CAR2, 1, TT)), t) :- time(t), place(START), m12_bring_cars(bring_cars(START, ID), P2, LOC2, CAR2, TT), checked_state_m12_bring_cars_0(at_car(CAR2, LOC2), TT), checked_state_m12_bring_cars_1(at_person(P2, LOC2), TT), checked_state_m12_bring_cars_2(equals(START, LOC2), TT), causable(drive_wrapper(P2, LOC2, START, CAR2, @id("m12_bring_cars", START, P2, LOC2, CAR2, 0, TT)), TT, t), t >= TT.

taskTBA(prepare_trip(FROM, @id("m13_go_hiking", CPL, TO, FROM, P1, P2, 0, t)), t) :- time(t), place(FROM), m13_go_hiking(go_hiking(CPL, TO, ID), FROM, P1, P2, t), checked_state_m13_go_hiking_0(partners(CPL, P1, P2), t), checked_state_m13_go_hiking_1(at_person(P1, FROM), t), checked_state_m13_go_hiking_2(at_person(P2, FROM), t), checked_state_m13_go_hiking_3(equals(P1, P2), t).
taskTBA(trip_to1(CPL, TO, @id("m13_go_hiking", CPL, TO, FROM, P1, P2, 1, TT)), t) :- time(t), couple(CPL), place(TO), m13_go_hiking(go_hiking(CPL, TO, ID), FROM, P1, P2, TT), checked_state_m13_go_hiking_0(partners(CPL, P1, P2), TT), checked_state_m13_go_hiking_1(at_person(P1, FROM), TT), checked_state_m13_go_hiking_2(at_person(P2, FROM), TT), checked_state_m13_go_hiking_3(equals(P1, P2), TT), causable(prepare_trip(FROM, @id("m13_go_hiking", CPL, TO, FROM, P1, P2, 0, TT)), TT, t), t >= TT.

taskTBA(prepare_trip(FROM, @id("m14_everyone_go_hiking", TO, FROM, CPL, P1, P2, 0, t)), t) :- time(t), place(FROM), m14_everyone_go_hiking(everyone_go_hiking(TO, ID), FROM, CPL, P1, P2, t), checked_state_m14_everyone_go_hiking_0(partners(CPL, P1, P2), t), checked_state_m14_everyone_go_hiking_1(at_person(P1, FROM), t), checked_state_m14_everyone_go_hiking_2(at_person(P2, FROM), t), checked_state_m14_everyone_go_hiking_3(equals(P1, P2), t).
taskTBA(trip_to1(CPL, TO, @id("m14_everyone_go_hiking", TO, FROM, CPL, P1, P2, 1, TT)), t) :- time(t), couple(CPL), place(TO), m14_everyone_go_hiking(everyone_go_hiking(TO, ID), FROM, CPL, P1, P2, TT), checked_state_m14_everyone_go_hiking_0(partners(CPL, P1, P2), TT), checked_state_m14_everyone_go_hiking_1(at_person(P1, FROM), TT), checked_state_m14_everyone_go_hiking_2(at_person(P2, FROM), TT), checked_state_m14_everyone_go_hiking_3(equals(P1, P2), TT), causable(prepare_trip(FROM, @id("m14_everyone_go_hiking", TO, FROM, CPL, P1, P2, 0, TT)), TT, t), t >= TT.

taskTBA(put_down(P, POS, T, @id("m_put_down_wrapper", P, POS, T, 0, t)), t) :- time(t), person(P), place(POS), tent(T), m_put_down_wrapper(put_down_wrapper(P, POS, T, ID), t), checked_state_m_put_down_wrapper_0(at_person(P, POS), t), checked_state_m_put_down_wrapper_1(at_tent(T, POS), t), checked_state_m_put_down_wrapper_2(up(T), t).

taskTBA(put_up(P, POS, T, @id("m_put_up_wrapper", P, POS, T, 0, t)), t) :- time(t), person(P), place(POS), tent(T), m_put_up_wrapper(put_up_wrapper(P, POS, T, ID), t), checked_state_m_put_up_wrapper_0(at_person(P, POS), t), checked_state_m_put_up_wrapper_1(at_tent(T, POS), t), checked_state_m_put_up_wrapper_2(down(T), t).

taskTBA(drive_passenger(P, FROM, TO, CAR, PAS, @id("m_drive_passenger_wrapper", P, FROM, TO, CAR, PAS, 0, t)), t) :- time(t), person(P), place(FROM), place(TO), car(CAR), person(PAS), m_drive_passenger_wrapper(drive_passenger_wrapper(P, FROM, TO, CAR, PAS, ID), t), checked_state_m_drive_passenger_wrapper_0(at_person(P, FROM), t), checked_state_m_drive_passenger_wrapper_1(at_car(CAR, FROM), t), checked_state_m_drive_passenger_wrapper_2(at_person(PAS, FROM), t), checked_state_m_drive_passenger_wrapper_3(equals(P, PAS), t).

taskTBA(drive(P, FROM, TO, CAR, @id("m_drive_wrapper", P, FROM, TO, CAR, 0, t)), t) :- time(t), person(P), place(FROM), place(TO), car(CAR), m_drive_wrapper(drive_wrapper(P, FROM, TO, CAR, ID), t), checked_state_m_drive_wrapper_0(at_person(P, FROM), t), checked_state_m_drive_wrapper_1(at_car(CAR, FROM), t).

taskTBA(drive_tent(P, FROM, TO, CAR, T, @id("m_drive_tent_wrapper", P, FROM, TO, CAR, T, 0, t)), t) :- time(t), person(P), place(FROM), place(TO), car(CAR), tent(T), m_drive_tent_wrapper(drive_tent_wrapper(P, FROM, TO, CAR, T, ID), t), checked_state_m_drive_tent_wrapper_0(at_person(P, FROM), t), checked_state_m_drive_tent_wrapper_1(at_car(CAR, FROM), t), checked_state_m_drive_tent_wrapper_2(at_tent(T, FROM), t), checked_state_m_drive_tent_wrapper_3(down(T), t).

taskTBA(drive_tent_passenger(P, FROM, TO, CAR, T, PAS, @id("m_drive_tent_passenger_wrapper", P, FROM, TO, CAR, T, PAS, 0, t)), t) :- time(t), person(P), place(FROM), place(TO), car(CAR), tent(T), person(PAS), m_drive_tent_passenger_wrapper(drive_tent_passenger_wrapper(P, FROM, TO, CAR, T, PAS, ID), t), checked_state_m_drive_tent_passenger_wrapper_0(at_person(P, FROM), t), checked_state_m_drive_tent_passenger_wrapper_1(at_car(CAR, FROM), t), checked_state_m_drive_tent_passenger_wrapper_2(at_tent(T, FROM), t), checked_state_m_drive_tent_passenger_wrapper_3(down(T), t), checked_state_m_drive_tent_passenger_wrapper_4(at_person(PAS, FROM), t), checked_state_m_drive_tent_passenger_wrapper_5(equals(P, PAS), t).

taskTBA(walk_together(T, TO, P1, FROM, P2, CPL, @id("m_walk_together_wrapper", T, TO, P1, FROM, P2, CPL, 0, t)), t) :- time(t), tent(T), place(TO), person(P1), place(FROM), person(P2), couple(CPL), m_walk_together_wrapper(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, ID), t), checked_state_m_walk_together_wrapper_0(at_tent(T, TO), t), checked_state_m_walk_together_wrapper_1(up(T), t), checked_state_m_walk_together_wrapper_2(at_person(P1, FROM), t), checked_state_m_walk_together_wrapper_3(next(FROM, TO), t), checked_state_m_walk_together_wrapper_4(at_person(P2, FROM), t), checked_state_m_walk_together_wrapper_5(equals(P1, P2), t), checked_state_m_walk_together_wrapper_6(walked(CPL, FROM), t), checked_state_m_walk_together_wrapper_7(partners(CPL, P1, P2), t).

% Causable rules for compound tasks

causable(trip_to1(CPL, TO, ID), TT, t) :- couple(CPL), place(TO), place(FROM), person(P1), person(P2), m0_trip_to1(trip_to1(CPL, TO, ID), FROM, P1, P2, TT), checked_state_m0_trip_to1_0(partners(CPL, P1, P2), TT), checked_state_m0_trip_to1_1(at_person(P1, FROM), TT), checked_state_m0_trip_to1_2(at_person(P2, FROM), TT), causable(trip_to2(CPL, FROM, TO, @id("m0_trip_to1", CPL, TO, FROM, P1, P2, 0, TT)), TT, t), t >= TT.

causable(trip_to2(CPL, FROM, TO, ID), TT, t) :- couple(CPL), place(FROM), place(TO), m1_trip_to2(trip_to2(CPL, FROM, TO, ID), TT), checked_state_m1_trip_to2_0(equals(FROM, TO), TT), causable(nop(@id("m1_trip_to2", CPL, FROM, TO, 0, TT)), TT, t), t >= TT.
causable(trip_to2(CPL, FROM, TO, ID), TT, t) :- couple(CPL), place(FROM), place(TO), place(MID), m2_trip_to2(trip_to2(CPL, FROM, TO, ID), MID, TT), checked_state_m2_trip_to2_0(next(FROM, MID), TT), causable(trip_to2(CPL, MID, TO, @id("m2_trip_to2", CPL, FROM, TO, MID, 1, TT)), TT2, t), t >= TT2.
causable(trip_to2(CPL, FROM, TO, ID), TT, t) :- couple(CPL), place(FROM), place(TO), person(P1), car(CAR1), person(P2), car(CAR2), tent(T), m3_trip_to2(trip_to2(CPL, FROM, TO, ID), P1, CAR1, P2, CAR2, T, TT), checked_state_m3_trip_to2_0(next(FROM, TO), TT), checked_state_m3_trip_to2_1(partners(CPL, P1, P2), TT), checked_state_m3_trip_to2_2(at_person(P1, FROM), TT), checked_state_m3_trip_to2_3(at_person(P2, FROM), TT), checked_state_m3_trip_to2_4(at_car(CAR1, FROM), TT), checked_state_m3_trip_to2_5(at_car(CAR2, FROM), TT), checked_state_m3_trip_to2_6(at_tent(T, FROM), TT), causable(drive_wrapper(P2, FROM, TO, CAR2, @id("m3_trip_to2", CPL, FROM, TO, P1, CAR1, P2, CAR2, T, 8, TT)), TT9, t), t >= TT9.

causable(walk_everyone(T, TO, FROM, ID), TT, t) :- tent(T), place(TO), place(FROM), m4_walk_everyone(walk_everyone(T, TO, FROM, ID), TT), checked_state_m4_walk_everyone_typing(T, TO, FROM, TT), causable(nop(@id("m4_walk_everyone", T, TO, FROM, 0, TT)), TT, t), t >= TT.
causable(walk_everyone(T, TO, FROM, ID), TT, t) :- tent(T), place(TO), place(FROM), person(P1), person(P2), couple(CPL), m5_walk_everyone(walk_everyone(T, TO, FROM, ID), P1, P2, CPL, TT), checked_state_m5_walk_everyone_0(next(FROM, TO), TT), checked_state_m5_walk_everyone_1(partners(CPL, P1, P2), TT), checked_state_m5_walk_everyone_2(at_person(P1, FROM), TT), checked_state_m5_walk_everyone_3(at_person(P2, FROM), TT), causable(walk_everyone(T, TO, FROM, @id("m5_walk_everyone", T, TO, FROM, P1, P2, CPL, 1, TT)), TT2, t), t >= TT2.

causable(prepare_trip(START, ID), TT, t) :- place(START), m6_prepare_trip(prepare_trip(START, ID), TT), checked_state_m6_prepare_trip_typing(START, TT), causable(bring_cars(START, @id("m6_prepare_trip", START, 1, TT)), TT2, t), t >= TT2.

causable(bring_tent(START, ID), TT, t) :- place(START), person(P), place(LOC), car(CAR), tent(T), m7_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, TT), checked_state_m7_bring_tent_0(at_tent(T, LOC), TT), checked_state_m7_bring_tent_1(at_person(P, LOC), TT), checked_state_m7_bring_tent_2(at_car(CAR, LOC), TT), checked_state_m7_bring_tent_3(equals(LOC, START), TT), checked_state_m7_bring_tent_4(down(T), TT), causable(drive_tent_wrapper(P, LOC, START, CAR, T, @id("m7_bring_tent", START, P, LOC, CAR, T, 0, TT)), TT, t), t >= TT.
causable(bring_tent(START, ID), TT, t) :- place(START), person(P), place(LOC), car(CAR), tent(T), m8_bring_tent(bring_tent(START, ID), P, LOC, CAR, T, TT), checked_state_m8_bring_tent_0(at_tent(T, LOC), TT), checked_state_m8_bring_tent_1(at_person(P, LOC), TT), checked_state_m8_bring_tent_2(at_car(CAR, LOC), TT), checked_state_m8_bring_tent_3(equals(LOC, START), TT), checked_state_m8_bring_tent_4(up(T), TT), causable(drive_tent_wrapper(P, LOC, START, CAR, T, @id("m8_bring_tent", START, P, LOC, CAR, T, 1, TT)), TT2, t), t >= TT2.
causable(bring_tent(START, ID), TT, t) :- place(START), tent(T), m9_bring_tent(bring_tent(START, ID), T, TT), checked_state_m9_bring_tent_0(at_tent(T, START), TT), checked_state_m9_bring_tent_1(down(T), TT), causable(nop(@id("m9_bring_tent", START, T, 0, TT)), TT, t), t >= TT.
causable(bring_tent(START, ID), TT, t) :- place(START), person(P), tent(T), m10_bring_tent(bring_tent(START, ID), P, T, TT), checked_state_m10_bring_tent_0(at_tent(T, START), TT), checked_state_m10_bring_tent_1(at_person(P, START), TT), checked_state_m10_bring_tent_2(up(T), TT), causable(put_down_wrapper(P, START, T, @id("m10_bring_tent", START, P, T, 0, TT)), TT, t), t >= TT.

causable(bring_cars(START, ID), TT, t) :- place(START), car(CAR1), car(CAR2), m11_bring_cars(bring_cars(START, ID), CAR1, CAR2, TT), checked_state_m11_bring_cars_0(at_car(CAR1, START), TT), checked_state_m11_bring_cars_1(at_car(CAR2, START), TT), checked_state_m11_bring_cars_2(equals(CAR1, CAR2), TT), causable(nop(@id("m11_bring_cars", START, CAR1, CAR2, 0, TT)), TT, t), t >= TT.
causable(bring_cars(START, ID), TT, t) :- place(START), person(P2), place(LOC2), car(CAR2), m12_bring_cars(bring_cars(START, ID), P2, LOC2, CAR2, TT), checked_state_m12_bring_cars_0(at_car(CAR2, LOC2), TT), checked_state_m12_bring_cars_1(at_person(P2, LOC2), TT), checked_state_m12_bring_cars_2(equals(START, LOC2), TT), causable(bring_cars(START, @id("m12_bring_cars", START, P2, LOC2, CAR2, 1, TT)), TT2, t), t >= TT2.

causable(go_hiking(CPL, TO, ID), TT, t) :- couple(CPL), place(TO), place(FROM), person(P1), person(P2), m13_go_hiking(go_hiking(CPL, TO, ID), FROM, P1, P2, TT), checked_state_m13_go_hiking_0(partners(CPL, P1, P2), TT), checked_state_m13_go_hiking_1(at_person(P1, FROM), TT), checked_state_m13_go_hiking_2(at_person(P2, FROM), TT), checked_state_m13_go_hiking_3(equals(P1, P2), TT), causable(trip_to1(CPL, TO, @id("m13_go_hiking", CPL, TO, FROM, P1, P2, 1, TT)), TT2, t), t >= TT2.

causable(everyone_go_hiking(TO, ID), TT, t) :- place(TO), place(FROM), couple(CPL), person(P1), person(P2), m14_everyone_go_hiking(everyone_go_hiking(TO, ID), FROM, CPL, P1, P2, TT), checked_state_m14_everyone_go_hiking_0(partners(CPL, P1, P2), TT), checked_state_m14_everyone_go_hiking_1(at_person(P1, FROM), TT), checked_state_m14_everyone_go_hiking_2(at_person(P2, FROM), TT), checked_state_m14_everyone_go_hiking_3(equals(P1, P2), TT), causable(trip_to1(CPL, TO, @id("m14_everyone_go_hiking", TO, FROM, CPL, P1, P2, 1, TT)), TT2, t), t >= TT2.

causable(put_down_wrapper(P, POS, T, ID), TT, t) :- person(P), place(POS), tent(T), m_put_down_wrapper(put_down_wrapper(P, POS, T, ID), TT), checked_state_m_put_down_wrapper_0(at_person(P, POS), TT), checked_state_m_put_down_wrapper_1(at_tent(T, POS), TT), checked_state_m_put_down_wrapper_2(up(T), TT), causable(put_down(P, POS, T, @id("m_put_down_wrapper", P, POS, T, 0, TT)), TT, t), t >= TT.

causable(put_up_wrapper(P, POS, T, ID), TT, t) :- person(P), place(POS), tent(T), m_put_up_wrapper(put_up_wrapper(P, POS, T, ID), TT), checked_state_m_put_up_wrapper_0(at_person(P, POS), TT), checked_state_m_put_up_wrapper_1(at_tent(T, POS), TT), checked_state_m_put_up_wrapper_2(down(T), TT), causable(put_up(P, POS, T, @id("m_put_up_wrapper", P, POS, T, 0, TT)), TT, t), t >= TT.

causable(drive_passenger_wrapper(P, FROM, TO, CAR, PAS, ID), TT, t) :- person(P), place(FROM), place(TO), car(CAR), person(PAS), m_drive_passenger_wrapper(drive_passenger_wrapper(P, FROM, TO, CAR, PAS, ID), TT), checked_state_m_drive_passenger_wrapper_0(at_person(P, FROM), TT), checked_state_m_drive_passenger_wrapper_1(at_car(CAR, FROM), TT), checked_state_m_drive_passenger_wrapper_2(at_person(PAS, FROM), TT), checked_state_m_drive_passenger_wrapper_3(equals(P, PAS), TT), causable(drive_passenger(P, FROM, TO, CAR, PAS, @id("m_drive_passenger_wrapper", P, FROM, TO, CAR, PAS, 0, TT)), TT, t), t >= TT.

causable(drive_wrapper(P, FROM, TO, CAR, ID), TT, t) :- person(P), place(FROM), place(TO), car(CAR), m_drive_wrapper(drive_wrapper(P, FROM, TO, CAR, ID), TT), checked_state_m_drive_wrapper_0(at_person(P, FROM), TT), checked_state_m_drive_wrapper_1(at_car(CAR, FROM), TT), causable(drive(P, FROM, TO, CAR, @id("m_drive_wrapper", P, FROM, TO, CAR, 0, TT)), TT, t), t >= TT.

causable(drive_tent_wrapper(P, FROM, TO, CAR, T, ID), TT, t) :- person(P), place(FROM), place(TO), car(CAR), tent(T), m_drive_tent_wrapper(drive_tent_wrapper(P, FROM, TO, CAR, T, ID), TT), checked_state_m_drive_tent_wrapper_0(at_person(P, FROM), TT), checked_state_m_drive_tent_wrapper_1(at_car(CAR, FROM), TT), checked_state_m_drive_tent_wrapper_2(at_tent(T, FROM), TT), checked_state_m_drive_tent_wrapper_3(down(T), TT), causable(drive_tent(P, FROM, TO, CAR, T, @id("m_drive_tent_wrapper", P, FROM, TO, CAR, T, 0, TT)), TT, t), t >= TT.

causable(drive_tent_passenger_wrapper(P, FROM, TO, CAR, T, PAS, ID), TT, t) :- person(P), place(FROM), place(TO), car(CAR), tent(T), person(PAS), m_drive_tent_passenger_wrapper(drive_tent_passenger_wrapper(P, FROM, TO, CAR, T, PAS, ID), TT), checked_state_m_drive_tent_passenger_wrapper_0(at_person(P, FROM), TT), checked_state_m_drive_tent_passenger_wrapper_1(at_car(CAR, FROM), TT), checked_state_m_drive_tent_passenger_wrapper_2(at_tent(T, FROM), TT), checked_state_m_drive_tent_passenger_wrapper_3(down(T), TT), checked_state_m_drive_tent_passenger_wrapper_4(at_person(PAS, FROM), TT), checked_state_m_drive_tent_passenger_wrapper_5(equals(P, PAS), TT), causable(drive_tent_passenger(P, FROM, TO, CAR, T, PAS, @id("m_drive_tent_passenger_wrapper", P, FROM, TO, CAR, T, PAS, 0, TT)), TT, t), t >= TT.

causable(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, ID), TT, t) :- tent(T), place(TO), person(P1), place(FROM), person(P2), couple(CPL), m_walk_together_wrapper(walk_together_wrapper(T, TO, P1, FROM, P2, CPL, ID), TT), checked_state_m_walk_together_wrapper_0(at_tent(T, TO), TT), checked_state_m_walk_together_wrapper_1(up(T), TT), checked_state_m_walk_together_wrapper_2(at_person(P1, FROM), TT), checked_state_m_walk_together_wrapper_3(next(FROM, TO), TT), checked_state_m_walk_together_wrapper_4(at_person(P2, FROM), TT), checked_state_m_walk_together_wrapper_5(equals(P1, P2), TT), checked_state_m_walk_together_wrapper_6(walked(CPL, FROM), TT), checked_state_m_walk_together_wrapper_7(partners(CPL, P1, P2), TT), causable(walk_together(T, TO, P1, FROM, P2, CPL, @id("m_walk_together_wrapper", T, TO, P1, FROM, P2, CPL, 0, TT)), TT, t), t >= TT.
