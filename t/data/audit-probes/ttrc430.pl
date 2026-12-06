my @x = (1, 2); sub c { $x[0] = 9; "c" } my %t = (v => shift(@x), w => c()); print $t{v} // "u", "\n";
