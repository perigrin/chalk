my $x = {k => 1}; sub g { $x->{k} = 9; join ",", map { $_ // "u" } @_ } print g($x->{k}), "\n";
