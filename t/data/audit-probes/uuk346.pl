our $x = 1; my $g = \*x; my @l = map { $_ // "u" } $$g, do { $x = 9; "d" }; print join(",", @l), "\n";
