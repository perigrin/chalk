my $x = "a\n"; my @l = (chomp($x), $x = 9); print join(",", map { $_ // "u" } @l), "\n";
