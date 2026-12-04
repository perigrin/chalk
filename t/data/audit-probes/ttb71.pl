my @x = (1, 2); my $s = join "-", (map { $_ * 2 } @x), do { @x = (); "d" }; print "$s\n";
