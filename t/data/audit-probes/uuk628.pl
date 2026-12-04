my $x = 1; my @l = map { $_ // "u" } (sub { $_[0] })->($x), do { $x = 9; "d" }; print join(",", @l), "\n";
