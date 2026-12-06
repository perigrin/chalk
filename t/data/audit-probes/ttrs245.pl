my $x; sub g { join(",", map { $_ // "u" } @_) } print g($x--, $x--, $x), "\n";
