my $x = 1; sub id { $_[0] } sub c { $x = 9; "c" } my @l = (id($x), c()); print join(",", map { $_ // "u" } @l), "\n";
