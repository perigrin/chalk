my $x = "a"; sub lv :lvalue { $x } sub c { $x = 9; "c" } my %t = (v => lv(), w => c()); print $t{v} // "u", "\n";
