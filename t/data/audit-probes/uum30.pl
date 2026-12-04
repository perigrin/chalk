my @a = (1, 2); sub f { $_[2] = 9; scalar @_ } print f(@a), scalar(@a), "\n"; sub g { $#_ } print g(@a, @a), g(), "\n";
