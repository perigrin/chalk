my %x = (a => 1); my $r = \%x; my @l = map { $_ // "u" } $r->{a}, do { $x{a} = 9; "d" }; print join(",", @l), "\n";
