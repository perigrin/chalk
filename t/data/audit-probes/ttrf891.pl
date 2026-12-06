my $x = 1; sub g { undef $x if @_ > 0; join ",", map { $_ // "u" } @_ } print g($x), "\n";
