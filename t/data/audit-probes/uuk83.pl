my $x = 1; my $s = join ",", (my $t = $x), do { $x = 9; "d" }; print "$s\n";
