my %x = (k => 1); sub c { $x{k} = 9; "c" } my @l = (delete $x{k}, c()); print join(",", map { $_ // "u" } @l), "\n";
