my $x = "a"; sub c { $x = 9; "c" } my $t = [substr($x, 0, 1), c()]; print join(",", map { $_ // "u" } @$t), "\n";
