my $x = 1; sub g { undef($x); join(",", map { $_ // "u" } @_) } print g($x), "\n";
