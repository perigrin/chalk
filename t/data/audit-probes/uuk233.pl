my @x = (1, 2); my $s = join ",", $x[1], do { @x = reverse @x; "d" }; print "$s\n";
