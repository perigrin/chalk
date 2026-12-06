my @x = (1, 2); sub c { $x[0] = 9; "c" } my $t = [shift(@x), c()]; print join(",", map { $_ // "u" } @$t), "\n";
