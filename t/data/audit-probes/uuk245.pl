my @x = (1, 2); my $s = join ",", $x[1], do { splice(@x, 0, 0, 7); "d" }; print "$s\n";
