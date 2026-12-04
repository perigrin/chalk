my @x = (1, 2); my $s = join ",", $x[1], do { @x = (5, 6); "d" }; print "$s\n";
