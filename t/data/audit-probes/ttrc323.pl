my $x = "a"; sub lv :lvalue { $x } sub c { $x = 9; "c" } my ($p, $q) = (lv(), c()); print $p // "u", "\n";
