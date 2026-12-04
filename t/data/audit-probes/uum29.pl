my @a = (1, 2); sub f { push @_, 3; scalar @_ } print f(@a), scalar(@a), "\n"; sub g { shift; shift; scalar @_ } print g(@a), scalar(@a), "\n";
