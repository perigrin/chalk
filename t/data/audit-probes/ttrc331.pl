my $x = "a"; sub rv { $x } sub c { $x = 9; "c" } my $t = [rv(), c()]; print join(",", map { $_ // "u" } @$t), "\n";
