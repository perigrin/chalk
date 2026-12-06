my %x = (k => 1); sub c { %x = (j => 2); "c" } my $t = [keys %x, c()]; print join(",", map { $_ // "u" } @$t), "\n";
