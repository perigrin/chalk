my $x = {a => 1}; my @l = map { $_ // "u" } keys %$x, do { $x->{b} = 9; "d" }; print join(",", @l), "\n";
