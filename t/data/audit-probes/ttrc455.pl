my %x = (k => 1); sub c { delete $x{k}; "c" } my ($p, $q) = (exists $x{k}, c()); print $p // "u", "\n";
