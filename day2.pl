fileext(raw, 'input').
fileext(sample, 'sample').

parsed_data(Type, Data) :-
    fileext(Type, Ext),
    string_concat('day2.', Ext, Filename),
    read_file_to_string(Filename, Text, []),
    split_string(Text, "\n", "\n\r", Lines),
    maplist(string_chars, Lines, Data).

base([r, o, y, g, b, v]).

distance(X,Y,Dist) :-
    base(L),
    length(L, N),
    nth0(XN, L, X, _),
    nth0(YN, L, Y, _),
    (   XN < YN
      -> Dist is YN - XN
      ;   Dist is YN - XN + N).

total_distance_([], N) :- N is 0.
total_distance_([_], N) :- N is 0.
total_distance_([X,Y|T], N) :-
    total_distance_([Y|T], N0),
    distance(X, Y, D),
    N is N0 + D.

total_distance(L, N) :- total_distance_([r|L], N).

% the list reversed from the first element backwards
base2(L) :-
    base(L0),
    L0 = [r|T],
    reverse(T, R),
    L = [r|R].

group(L, G) :-
    msort(L, Sorted),
    clumped(Sorted, G).

count(G, X, C) :- (member(X-C, G) -> true ; C is 0).

max_distance_from_step_([], _, _, Acc, N) :- N is Acc.

max_distance_from_step_(Chars, State, CurrentChar, Acc, N) :-
    [C | Rest] = Chars,
    count(State, C, Count),
    (Count = 0
        -> max_distance_from_step_(Rest, State, CurrentChar, Acc, N)
        ;   distance(CurrentChar, C, Dist),
            NewAcc is Acc + Dist + 6 * (Count-1),
            max_distance_from_step_(Rest, State, C, NewAcc, N)
    ).




max_distance(L, R) :-
    group(L, State),
    base2(Chars),
    max_distance_from_step_(Chars, State, r, 0, R).

part1 :- parsed_data(raw, N), maplist(total_distance, N, R), writeln(R).
part2 :-
    parsed_data(raw, N),
    maplist(max_distance, N, R),
    writeln(R).
all :- part1, part2, halt.
