my $x = 1; sub g { $x = 9; my @c = @_; "@c" } print g($x), "\n";
