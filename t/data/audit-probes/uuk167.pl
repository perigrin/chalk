my @x = (1); my $r = \@x; my $s = join ",", $r->[0], do { $x[0] = 9; "d" }; print "$s\n";
