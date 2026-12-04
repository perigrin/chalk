my %x = (a => 1); my $k = "a"; sub c { $k = "b"; "c" } my @l = ($x{$k}, c()); print join(",", map { $_ // "u" } @l), "\n";
