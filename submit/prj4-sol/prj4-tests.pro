#!/usr/bin/env -S prolog
%-*- mode: prolog -*-

:- module('prj4_tests', []).

:- use_module('prj4-sol.pro').

%%%%%%%%%%%%%%%%%%%%%%%%%%%%% divisible_int1 %%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- begin_tests(divisible_int1, []).
test(first, [all(X == [12])]) :-
    divisible_int1([12, 6, 7], [2, 3], X).
test(last, [all(X == [49])]) :-
    divisible_int1([15, 75, 49], [2, 6, 7], X).
test(fail, [fail]) :-
    divisible_int1([13, 79, 43], [2, 6, 7], _X).    
:- end_tests(divisible_int1).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%% divisible_int2 %%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- begin_tests(divisible_int2, []).
test(first, [set(X == [12, 12, 6, 6])]) :-
    divisible_int2([12, 6, 7], [2, 3], X).
test(last, [set(X == [49])]) :-
    divisible_int2([15, 75, 49], [2, 6, 7], X).
test(multi, [set(X == [10, 10, 30, 30, 30, 7])]) :-
    divisible_int2([10, 30, 7], [2, 3, 6, 7], X).
test(fail, [fail]) :-
    divisible_int1([13, 79, 43], [2, 6, 7], _X).    
:- end_tests(divisible_int2).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% lt_pairs/2 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- begin_tests(lt_pairs, []).
test(empty, [all(X == [[]])]) :- 
    lt_pairs([], X).
test(one, [all(X == [[]])]) :- 
    lt_pairs([1], X).
test(two_pairs, [set(X == [[(1, 2), (2, 3)]])]) :-
     lt_pairs([1, 2, 3], X).
test(none, [set(X == [[]])]) :-
     lt_pairs([4, 3, 2, 1], X).
test(some, [set(X == [[(3, 4), (1, 2), (2, 3), (3, 4), (1, 2)]])]) :-
     lt_pairs([3, 4, 1, 2, 3, 4, 3, 1, 2], X).
:- end_tests(lt_pairs).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%% mid_element/2 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- begin_tests(mid_element, []).
test(fail, [fail]) :- mid_element([], _).
test(one, [all(X == [22])]) :- mid_element([22], X).
test(three, [all(X == [22])]) :- mid_element([110, 22, 4], X).
test(seven, [all(X == [d])]) :- mid_element([a, b, c, d, e, f, g], X).
test(even, [fail]) :- mid_element([110, 22, 4, 5], _X).
:- end_tests(mid_element).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% graph_path/1 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- begin_tests(graph_path, []).
test(trivial, [set(X = [[a]])]) :-
    graph_path(a, a, [(b, c), (a, b), (b, a), (c, b)], X).
test(single, [set(X = [[a, b]])]) :-
    graph_path(a, b, [(b, c), (a, b)], X).
test(multi, [set(X = [[a, b, c, e], [a, b, c, d, e], [a, b, c, f, d, e]])]) :-
    G = [(a, b), (b, c), (c, d), (c, f), (f, d), (c, g), (g, h),
	 (d, e), (c, e)],
    graph_path(a, e, G, X).
test(loops, [set(X = [[a, b, c]])]) :-
    graph_path(a, c, [(b, c), (a, b), (b, a), (c, b)], X).
test(none, [set(X = [])]) :-
    graph_path(c, a, [(b, c), (a, b)], X).
:- end_tests(graph_path).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% sub_list/3 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- begin_tests(sub_list, []).
test(one, [set(X = [[1],[2],[3],[4],[5]])]) :-
    sub_list([1, 2, 3, 4, 5], 1, X).
test(two, [set(X = [[1,2],[2,3],[3,4],[4,5]])]) :-
    sub_list([1, 2, 3, 4, 5], 2, X).
test(three, [set(X = [[1,2,3],[2,3,4],[3,4,5]])]) :-
    sub_list([1, 2, 3, 4, 5], 3, X).
test(four, [set(X = [[1,2,3,4],[2,3,4,5]])]) :-
    sub_list([1, 2, 3, 4, 5], 4, X).
test(five, [all(X = [[1,2,3,4,5]])]) :-
    sub_list([1, 2, 3, 4, 5], 5, X).
test(six, [fail]) :-
    sub_list([1, 2, 3, 4, 5], 6, _).
:- end_tests(sub_list).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% sub_seq/3 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- begin_tests(sub_seq, []).
test(one, [set(X = [[1],[2],[3],[4],[5]])]) :-
    sub_seq([1, 2, 3, 4, 5], 1, X).
test(two, [set(X = [[1,2],[1,3],[1,4],[1,5],[2,3],[2,4],[2,5],
		    [3,4],[3,5],[4,5]])]) :-
    sub_seq([1, 2, 3, 4, 5], 2, X).
test(three, [set(X = [[1,2,3],[1,2,4],[1,2,5],[1,3,4],[1,3,5],[1,4,5],
		      [2,3,4],[2,3,5],[2,4,5],[3,4,5]])]) :-
    sub_seq([1, 2, 3, 4, 5], 3, X).
test(four, [set(X = [[1,2,3,4],[1,2,3,5],[1,2,4,5],[1,3,4,5],[2,3,4,5]])]) :-
    sub_seq([1, 2, 3, 4, 5], 4, X).
test(five, [all(X = [[1,2,3,4,5]])]) :-
    sub_seq([1, 2, 3, 4, 5], 5, X).
test(six, [fail]) :-
    sub_seq([1, 2, 3, 4, 5], 6, _).
:- end_tests(sub_seq).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% main/0 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

main :-
    current_prolog_flag(argv, Argv),

    %the following option does not work on remote.cs, but can be used
    %in gradescope by installing at least version 9.2.5
    %set_test_options([format(log)]),

    (length(Argv, 0) -> run_tests ; run_tests(Argv)).

:-initialization(main, main).
