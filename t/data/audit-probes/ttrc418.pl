my @x = (1, 2); sub c { $x[1] = 9; "c" } my %t = (v => $x[$#x], w => c()); print $t{v} // "u", "\n";
