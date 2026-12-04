my @x = (1, 2); my $s = join ",", $x[0], do { unshift @x, 9; "d" }; print "$s\n";
