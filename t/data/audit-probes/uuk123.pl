my $x = 1; my $r = \$x; my $rr = \$r; sub c { $x = 9; "c" } my @l = ($$$rr, c()); print join(",", map { $_ // "u" } @l), "\n";
