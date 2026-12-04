our $x = 1; my $g = \*x; sub c { $x = 9; "c" } my @l = ($$g, c()); print join(",", map { $_ // "u" } @l), "\n";
