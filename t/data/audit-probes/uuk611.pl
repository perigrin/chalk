my $x = 1; my $s = join ",", sort($x), do { $x = 9; "d" }; print "$s\n";
