my @x = (1, 2); my $i = 0; my $s = join ",", $x[$i], do { $i = 1; "d" }; print "$s\n";
