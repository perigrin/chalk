my %x = (k => 1); sub c { delete $x{k}; "c" } my @l = (exists $x{k}, c()); print join(",", map { $_ // "u" } @l), "\n";
