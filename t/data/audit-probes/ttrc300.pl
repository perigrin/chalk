my $x = "a"; my $cp; sub c { $cp = 9; "c" } my @l = (($cp = $x), c()); print join(",", map { $_ // "u" } @l), "\n";
