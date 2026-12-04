my @x = (2, 1); my $s = join ",", $x[1], do { @x = sort @x; "d" }; print "$s\n";
