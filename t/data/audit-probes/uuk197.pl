my @x = (1, 2); my $s = join ",", @x[0, 1], do { $x[0] = 9; "d" }; print "$s\n";
