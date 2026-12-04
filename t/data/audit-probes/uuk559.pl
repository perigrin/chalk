my $x = {a => 1}; sub g { $x->{b} = 9; join ",", map { $_ // "u" } @_ } print g(exists $x->{b}), "\n";
