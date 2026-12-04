my @x = (1, 2); my $s = join ",", $x[$#x], do { push @x, 9; "d" }; print "$s\n";
