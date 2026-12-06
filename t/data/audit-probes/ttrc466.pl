my %x = (k => 1); sub c { $x{k} = 9; "c" } my %t = (v => values %x, w => c()); print $t{v} // "u", "\n";
