my @x = (1, 2); my $i = 0; my $s = join ",", $x[$i], do { $x[0] = 9; "d" }; print "$s\n";
