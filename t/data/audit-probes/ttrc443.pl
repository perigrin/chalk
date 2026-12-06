my %x = (k => 1); sub c { $x{k} = 9; "c" } my ($p, $q) = (delete $x{k}, c()); print $p // "u", "\n";
