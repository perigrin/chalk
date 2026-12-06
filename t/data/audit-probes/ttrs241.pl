my $x = 5; sub g { join(",", @_) } print g($x--, $x), g($x++, $x), "\n";
