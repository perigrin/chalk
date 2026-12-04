my @a = (1,2,3); sub f { join ",", map { $_ // "u" } @_ } print f(scalar(@a), push @a, 9), "\n";
