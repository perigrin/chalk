my @x = (1, 2); my $s = join ",", "a", do { $x[0] = 9; @x }; print "$s\n";
