my $x = 5; sub g { join(",", @_) } print g($x--, $x--, $x), "\n";
