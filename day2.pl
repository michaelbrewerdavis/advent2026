fileext(raw, 'input').
fileext(sample, 'sample').

parsed_data(Type, Data) :-
    fileext(Type, Ext),
    string_concat('day2.', Ext, Filename),
    read_file_to_string(Filename, Text, []),
    split_string(Text, "\n", "\n\r", Lines),
    maplist(string_chars, Lines, Data).

char_order([r, o, y, g, b, v]).

distance(X,Y,Dist) :-
    char_order(L),
    length(L, N),
    nth0(XN, L, X),
    nth0(YN, L, Y),
    (   XN < YN
      -> Dist is YN - XN
      ;   Dist is YN - XN + N).

total_distance_([], 0).
total_distance_([_], 0).
total_distance_([X,Y|T], N) :-
    total_distance_([Y|T], N0),
    distance(X, Y, D),
    N is N0 + D.

total_distance(L, N) :- total_distance_([r|L], N).

total_distance_foldl(L, N) :- foldl(total_distance_foldl_, [r|L], td_state(0, L), td_state(N, _)).

total_distance_foldl_(E, td_state(Acc, L), td_state(NewAcc, NewL)) :-
    (   [X|_] = L
    ->  distance(E, X, D),
        NewAcc is Acc + D,
        L = [_|NewL]
    ;   NewAcc is Acc,
        NewL = L
    ).

% the list reversed from the first element backwards
reverse_char_order(L) :-
    char_order([r|T]),
    reverse(T, R),
    L = [r|R].

group(L, G) :-
    msort(L, Sorted),
    clumped(Sorted, G).

count(G, X, C) :- (member(X-C, G) -> true ; C is 0).

max_distance_from_step_([], _, _, Acc, Acc).

max_distance_from_step_(Chars, State, CurrentChar, Acc, N) :-
    [C | Rest] = Chars,
    count(State, C, Count),
    (Count = 0
        -> max_distance_from_step_(Rest, State, CurrentChar, Acc, N)
        ;   distance(CurrentChar, C, Dist),
            distance(CurrentChar, CurrentChar, MaxDist),
            NewAcc is Acc + Dist + MaxDist * (Count-1),
            max_distance_from_step_(Rest, State, C, NewAcc, N)
    ).

max_distance(L, R) :-
    group(L, State),
    reverse_char_order(Chars),
    max_distance_from_step_(Chars, State, r, 0, R).

part1 :- parsed_data(raw, N), maplist(total_distance, N, R), writeln(R).
part1a :- parsed_data(raw, N), maplist(total_distance_foldl, N, R), writeln(R).
part2 :-
    parsed_data(raw, N),
    maplist(max_distance, N, R),
    writeln(R).
all :- part1, part1a, part2, halt.
