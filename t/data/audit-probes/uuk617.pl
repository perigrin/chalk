my $x = 1; my $s = join ",", reverse($x, 2), do { $x = 9; "d" }; print "$s\n";
