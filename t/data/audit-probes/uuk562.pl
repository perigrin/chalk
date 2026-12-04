my $x = {a => 1}; my @l = map { $_ // "u" } exists $x->{b}, do { $x->{b} = 9; "d" }; print join(",", @l), "\n";
