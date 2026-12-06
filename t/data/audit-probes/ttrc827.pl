my $x = "a"; my $w = \$x; sub c { $w = \"n"; "c" } my @l = ($$w, c()); print join(",", map { $_ // "u" } @l), "\n";
