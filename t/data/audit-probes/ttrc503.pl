my %x = (k => 1); sub c { $x{k} = 9; "c" } my ($p, $q) = (%x{"k"}, c()); print $p // "u", "\n";
