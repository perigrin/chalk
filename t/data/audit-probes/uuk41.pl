my $x = 1; my $z = 1; my $s = join ",", ($z and $x), do { $x = 9; "d" }; print "$s\n";
