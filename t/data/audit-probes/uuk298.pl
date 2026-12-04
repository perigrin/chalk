my %x = (a => 1); my $k = "a"; my @l = map { $_ // "u" } $x{$k}, do { $k = "b"; "d" }; print join(",", @l), "\n";
