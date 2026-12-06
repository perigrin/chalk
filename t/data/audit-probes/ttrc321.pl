my $x = "a"; sub lv :lvalue { $x } sub c { $x = 9; "c" } my $s = (lv()) . c(); print "$s\n";
