my @x = (1, 2); my $s = join ",", $x[1], do { push @x, 3; "d" }, scalar @x; print "$s\n";
