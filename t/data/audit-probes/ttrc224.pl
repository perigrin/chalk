my $x = "a"; sub c { $x = 9; "c" } my $t = [do { 1; $x }, c()]; print join(",", map { $_ // "u" } @$t), "\n";
