my $x = 1; sub c { $x = 9; "c" } my @l = ((sub { $_[0] })->($x), c()); print join(",", map { $_ // "u" } @l), "\n";
