my %x = (k => 1); sub c { delete $x{k}; "c" } my %t = (v => exists $x{k}, w => c()); print $t{v} // "u", "\n";
