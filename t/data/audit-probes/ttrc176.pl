my $x = "a"; sub c { $x = 9; "c" } my $t = [$x || "d", c()]; print join(",", map { $_ // "u" } @$t), "\n";
