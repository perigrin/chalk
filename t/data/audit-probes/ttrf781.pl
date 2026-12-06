my $x = {k => [1]}; sub g { $x->{k}[0] = 9; join ",", map { $_ // "u" } @_ } print g($x->{k}[0]), "\n";
