my $x = 1; my $s = join ",", (1, $x)[1], do { $x = 9; "d" }; print "$s\n";
