my $x = "a"; sub c { $x = 9; "c" } my $t = [eval { $x }, c()]; print join(",", map { $_ // "u" } @$t), "\n";
