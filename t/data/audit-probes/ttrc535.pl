my $x = "a"; sub c { $x = 9; "c" } my $t = [$x x 1, c()]; print join(",", map { $_ // "u" } @$t), "\n";
