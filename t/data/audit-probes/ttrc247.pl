my $x = "a"; sub c { $x = 9; "c" } my $t = [scalar($x), c()]; print join(",", map { $_ // "u" } @$t), "\n";
