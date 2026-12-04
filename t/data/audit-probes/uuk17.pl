my $x = 1; my $y = 2; my $z = 1; my $s = join ",", ($z ? $x : $y), do { $x = 9; "d" }; print "$s\n";
