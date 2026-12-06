my $x = {k => 1}; sub g { undef $x->{k}; join ",", map { $_ // "u" } @_ } print g($x->{k}), "\n";
