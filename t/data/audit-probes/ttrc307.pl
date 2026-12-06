my $x = "a"; my $cp; sub c { $cp = 9; "c" } my $t = [($cp = $x), c()]; print join(",", map { $_ // "u" } @$t), "\n";
