my %x = (k => 1); sub c { %x = (j => 2); "c" } my %t = (v => keys %x, w => c()); print $t{v} // "u", "\n";
