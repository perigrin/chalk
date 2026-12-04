my $x = 1; sub idl { @_ } sub c { $x = 9; "c" } my @l = (idl($x), c()); print join(",", map { $_ // "u" } @l), "\n";
