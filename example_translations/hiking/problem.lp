#program base.
% Object declarations
car(car0).
car(car1).
car(car2).
car(car3).
tent(tent0).
tent(tent1).
tent(tent2).
couple(couple0).
couple(couple1).
couple(couple2).
place(place0).
place(place1).
place(place2).
place(place3).
place(place4).
person(guy0).
person(girl0).
person(guy1).
person(girl1).
person(guy2).
person(girl2).

% Initial state
in_state(partners(couple0, guy0, girl0), 0).
in_state(at_person(guy0, place0), 0).
in_state(at_person(girl0, place0), 0).
in_state(walked(couple0, place0), 0).
in_state(at_tent(tent0, place0), 0).
in_state(down(tent0), 0).
in_state(partners(couple1, guy1, girl1), 0).
in_state(at_person(guy1, place0), 0).
in_state(at_person(girl1, place0), 0).
in_state(walked(couple1, place0), 0).
in_state(at_tent(tent1, place0), 0).
in_state(up(tent1), 0).
in_state(partners(couple2, guy2, girl2), 0).
in_state(at_person(guy2, place0), 0).
in_state(at_person(girl2, place0), 0).
in_state(walked(couple2, place0), 0).
in_state(at_tent(tent2, place0), 0).
in_state(down(tent2), 0).
in_state(at_car(car0, place0), 0).
in_state(at_car(car1, place0), 0).
in_state(at_car(car2, place0), 0).
in_state(at_car(car3, place0), 0).
in_state(next(place0, place1), 0).
in_state(next(place1, place2), 0).
in_state(next(place2, place3), 0).
in_state(next(place3, place4), 0).

% HTN Tasks
taskTBA(everyone_go_hiking(place4, "init_0"), 0).
#program step(t).

% Goal verification
plan_found(t) :- causable(everyone_go_hiking(place4, "init_0"), 0, t), t >= 0, time(t), in_state(walked(couple0, place4), t), in_state(walked(couple1, place4), t), in_state(walked(couple2, place4), t).