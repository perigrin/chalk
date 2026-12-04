my @x = (1); my $s = join ",", $x[3], do { $x[3] = 9; "d" }; print "$s\n";
