my %x = (a => 1); my $r = \%x; sub c { $x{a} = 9; "c" } my @l = ($r->{a}, c()); print join(",", map { $_ // "u" } @l), "\n";
