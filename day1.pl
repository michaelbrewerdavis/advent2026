fileext(raw, 'input').
fileext(sample, 'sample').

parsed_data(Type, Data) :-
    fileext(Type, Ext),
    string_concat('day1.', Ext, Filename),
    read_file_to_string(Filename, Text, []),
    split_string(Text, "\n", "\r", Lines),
    maplist(number_string, Data, Lines).

count([], _, 0).
count([X|T], X, C) :- count(T, X, N), C is N+1.
count([Y|T], X, C) :- dif(Y, X), count(T, X, C).

swap(X-Y, Y-X).

mostCommon3(Type, Order, X, Y, Z) :-
    parsed_data(Type, ParsedData),
    msort(ParsedData, Sorted),
    clumped(Sorted, Clumps),
    maplist(swap, Clumps, CountsWithTerms),
    sort(0, Order, CountsWithTerms, SortedCountsWithTerms),
    [_-X,_-Y,_-Z|_] = SortedCountsWithTerms.


part1 :- mostCommon3(raw, @>, X, Y, Z), R is X * Y * Z, format("Part 1: ~w~n", [R]).
part2 :- mostCommon3(raw, @<, X, Y, Z), R is X * Y * Z, format("Part 2: ~w~n", [R]).
all :- part1, part2, halt.
