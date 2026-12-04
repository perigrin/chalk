my %x = (a => 1); my $r = \%x; sub c { $x{a} = 9; "c" } my @l = (%$r, c()); print join(",", map { $_ // "u" } @l), "\n";
