%-*- mode: prolog -*-

:- module('prj4-tests', [
	      divisible_int1/3,
	      divisible_int2/3,
	      lt_pairs/2,
	      mid_element/2,
	      graph_path/4,
	      sub_list/3,
	      sub_seq/3
  ]).

/*********************** IMPORTANT RESTRICTIONS ************************/

/*

You may make use of the binary operators `=` (unify), `\=` (not
unify), is/2, arithmetic and relational operators, append/3, length/2,
member/2, reverse/2 but are *not* allowed to use any other features or
built-in Prolog procedures, unless expressly mentioned for that
exercise.  Violating this restriction in a significant way will result
in a zero on that exercise.

You may use `;` (or) and `->` (if-then).

You are not allowed to use any of Prolog's higher-order features or
extra-logical control features like cut, `call` or `setof`. Violating
this restriction will result in a *zero grade* for the *entire
project*.

Unless stated otherwise, you may introduce auxiliary helper
procedures.

*/


%%%%%%%%%%%%%%%%%%%%%%%%%%%%% divisible_int1 %%%%%%%%%%%%%%%%%%%%%%%%%%%%

% #1: "10-points"

% divisible_int1(Ints, Divisors, Int): Int is the first integer from integer
% list Ints which is divisible by an integer from integer list Divisors.
% Should return only the first such integer.
%
% *Restriction*: must be implements using recursion.  Cannot use any
% built-ins other than arithmetic primitives.
%
divisible_int1(_Ints, _Divisors, _Int) :- 'TODO'.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%% divisible_int2 %%%%%%%%%%%%%%%%%%%%%%%%%%%%

% #2: "10-points"

% divisible_int2(Ints, Divisors, Int): Int is an integer from integer
% list Ints which is divisible by an integer from integer list Divisors.
% Must return an Int as many times as it has divisors in Divisors.
%
% *Restriction*: cannot use recursion or any auxiliary procedures. 
%
% *Hint*: use Prolog builtins.
%
divisible_int2(_Ints, _Divisors, _Int) :- 'TODO'.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% lt_pairs/2 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% #3: "10-points"

% lt_pairs(Ints, Pairs): Pairs matches a list of pairs (N1, N2) such that
% N1 and N2 are consecutive elements in integer list Ints and N1 < N2.
%
lt_pairs(_Ints, _Pairs) :- 'TODO'.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% mid_element/2 %%%%%%%%%%%%%%%%%%%%%%%%%%%%

% #4: "10-points"

% mid_element(List, Mid): Mid is the middle element of list List
% having an odd number of elements.
%
% *Restriction*: cannot directly use recursion, must be implemented
%                using only built-in Prolog procedures.
%
mid_element(_List, _Mid) :- 'TODO'.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% graph_path/1 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% #5: "10-points"

% A directed graph G is represented as a list of pairs (X, Y), where
% each pair represents an edge from node X to node Y.

% graph_path(FromNode, ToNode, Graph, Path): succeeds if Path is
% a list of distinct nodes representing a path from FromNode to
% ToNode in graph Graph.  The first element of Path must be
% FromNode and the last element of Path must be ToNode.
%
graph_path(_FromNode, _ToNode, _Graph, _Path) :- 'TODO'.
				 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%% sub_list/3 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% #6: "10-points"

% sub_list(List, N, SubList): SubList is a consecutive sub-list of
% List having length N.
%
% *Restriction*: Must be implemented using a single rule without any
% auxiliary procedures.
%
sub_list(_List, _N, _SubList) :- 'TODO'.

	   
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% sub_seq/3 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% #7: "10-points"

% sub_seq(List, N, SubSeq): SubList is a sub-sequence (not necessarily
% consecutive) of List having length N.
%
sub_seq(_List, _N, _SubSeq) :- 'TODO'.

  
'TODO':-fail.  %remove this when done
