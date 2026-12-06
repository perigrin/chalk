my %x = (k => 1); sub c { $x{k} = 9; "c" } my %t = (v => delete $x{k}, w => c()); print $t{v} // "u", "\n";
