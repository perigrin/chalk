my $x = 1; sub c { undef $x; "c" } my @l = (defined($x), c()); print join(",", map { $_ // "u" } @l), "\n";
