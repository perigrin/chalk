my $x = 1; my $z = 5; my $r = \$x; sub c { $r = \$z; "c" } my @l = reverse($$r, c()); print join(",", map { $_ // "u" } @l), "\n";
