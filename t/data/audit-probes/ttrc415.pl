my @x = (1, 2); sub c { $x[1] = 9; "c" } my $t = [$x[$#x], c()]; print join(",", map { $_ // "u" } @$t), "\n";
