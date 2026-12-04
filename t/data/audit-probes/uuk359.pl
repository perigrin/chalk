our @x = (1); my $s = join ",", $x[0], do { $x[0] = 9; "d" }; print "$s\n";
