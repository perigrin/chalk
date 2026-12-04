my $x = 1; my $s = join ",", !$x, do { $x = 0; "d" }; print "$s\n";
