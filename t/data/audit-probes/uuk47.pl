my $x = 1; my $s = join ",", do { $x }, do { $x = 9; "d" }; print "$s\n";
