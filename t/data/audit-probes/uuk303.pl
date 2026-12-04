my %x = (a => 1); sub c { $x{b} = 9; "c" } my @l = ($x{b}, c()); print join(",", map { $_ // "u" } @l), "\n";
