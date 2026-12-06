my $x = "a"; sub lv :lvalue { $x } sub c { $x = 9; "c" } my $t = [lv(), c()]; print join(",", map { $_ // "u" } @$t), "\n";
