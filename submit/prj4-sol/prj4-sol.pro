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
% If current integer has a divisor then return the integer, else search remaining integer
divisible_int1([X|Xs], Divisors, Int) :- (has_divisor(X, Divisors) -> 
												Int = X
											;	divisible_int1(Xs, Divisors, Int)
										).
% Use helper function current divisor must be nonzero, 
% remainder is 0 for X to be divisible by D
% keep searching if not found 
has_divisor(X, [D|_]) :- 
	D =\= 0,
	X mod D =:= 0.
has_divisor(X, [_|Ds]) :- has_divisor(X, Ds).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%% divisible_int2 %%%%%%%%%%%%%%%%%%%%%%%%%%%%

% #2: "10-points"

% divisible_int2(Ints, Divisors, Int): Int is an integer from integer
% list Ints which is divisible by an integer from integer list Divisors.
% Must return an Int as many times as it has divisors in Divisors.
%
% *Restriction*: cannot use recursion or any auxiliary procedures. 
%
% *Hint*: use Prolog builtins.
% member picks an int and divisor D 
% If D divides int then succeed
% use member/2 from slides to select an integer from ints and select Divisor
divisible_int2(Ints, Divisors, Int) :- 
	member(Int, Ints),
	member(D, Divisors),
	D =\= 0,
	Int mod D =:= 0.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% lt_pairs/2 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% #3: "10-points"

% lt_pairs(Ints, Pairs): Pairs matches a list of pairs (N1, N2) such that
% N1 and N2 are consecutive elements in integer list Ints and N1 < N2.
% Look at consecutive pairs
% If X < Y then we keep it otherwise we skip it and continue from B
lt_pairs([], []).
lt_pairs([_], []).
% if first element less than second include the pair
lt_pairs([X,Y|Xs], [(X,Y)|Pairs]) :-
	X < Y,
	lt_pairs([Y|Xs], Pairs).
% if first element greater than(or equal to) second don't include
lt_pairs([X,Y|Xs], Pairs) :-
	X >= Y,
	lt_pairs([Y|Xs], Pairs).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% mid_element/2 %%%%%%%%%%%%%%%%%%%%%%%%%%%%

% #4: "10-points"

% mid_element(List, Mid): Mid is the middle e lement of list List
% having an odd number of elements.
%
% *Restriction*: cannot directly use recursion, must be implemented
%                using only built-in Prolog procedures.
% Can use append/3 and length/2 from the slides
% split into left, mid, and right 
% mid is the middle element when the front and back are same length of N
mid_element(List, Mid) :- 
	append(Left, [Mid|Right], List),
	length(Left, N),
	length(Right, N).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% graph_path/1 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% #5: "10-points"

% A directed graph G is represented as a list of pairs (X, Y), where
% each pair represents an edge from node X to node Y.

% graph_path(FromNode, ToNode, Graph, Path): succeeds if Path is
% a list of distinct nodes representing a path from FromNode to
% ToNode in graph Graph.  The first element of Path must be
% FromNode and the last element of Path must be ToNode.
% Looking at accumulating reverse on the slides
% start recursive search with fromnode already being visited
graph_path(FromNode, ToNode, Graph, Path) :- 
	path_rev(FromNode, ToNode, Graph, [FromNode], Path).

% base case: the path onlly contains the destination node
path_rev(Node, Node, _, _, [Node]).
% recursive case: current node is not in destination 
% need to follow an edge to a node that hasn't been visited
path_rev(FromNode, ToNode, Graph, Visited, [FromNode|Path]) :-
	FromNode \= ToNode,
	member((FromNode, NextNode), Graph),
	not_visited(NextNode, Visited),
	path_rev(NextNode, ToNode, Graph,
			[NextNode|Visited], Path).

% or we find that an element is not in the list
not_visited(_, []).
% nodes must differ from current visited node and from every remaining one
not_visited(Node, [X|Xs]) :-
	Node \= X,
	not_visited(Node, Xs).
				 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%% sub_list/3 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% #6: "10-points"

% sub_list(List, N, SubList): SubList is a consecutive sub-list of
% List having length N.
%
% *Restriction*: Must be implemented using a single rule without any
% auxiliary procedures.
% Sublist has to have N elements so we can use append to remove possible prefix
% use append to separate a consecutive sublist
% append(list1, list2, appendedList)
% check if it has size of N using length
sub_list(List, N, SubList) :- 
	N >= 0,
	append(_, Rest, List),
	append(SubList, _, Rest),
	length(SubList, N).

	   
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% sub_seq/3 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% #7: "10-points"

% sub_seq(List, N, SubSeq): SubList is a sub-sequence (not necessarily
% consecutive) of List having length N.
% base case : length zero is empty, remaining elements are irrelevant
sub_seq(_, 0, []).

% include curr x and decrease required element by 1
sub_seq([X|Xs], N, [X|SubSeq]) :-
	N > 0,
	N1 is N-1,
	sub_seq(Xs, N1, SubSeq).

% skip curr element, don't change n
sub_seq([_|Xs], N, SubSeq) :-
	N > 0,
	sub_seq(Xs, N, SubSeq).
