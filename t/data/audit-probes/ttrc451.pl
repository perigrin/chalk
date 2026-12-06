my %x = (k => 1); sub c { delete $x{k}; "c" } my $t = [exists $x{k}, c()]; print join(",", map { $_ // "u" } @$t), "\n";
