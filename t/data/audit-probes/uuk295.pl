my %x = (a => 1); my $k = "a"; sub g { $k = "b"; join ",", map { $_ // "u" } @_ } print g($x{$k}), "\n";
