my %x = (k => 1); sub c { $x{k} = 9; "c" } my $t = [%x, c()]; print join(",", map { $_ // "u" } @$t), "\n";
