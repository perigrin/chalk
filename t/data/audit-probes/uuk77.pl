my $x = 1; my $s = join ",", (($x) x 1), do { $x = 9; "d" }; print "$s\n";
