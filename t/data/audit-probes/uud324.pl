my $x = 1; my $z = 1; my $s = join ",", map { $_ // "u" } ($z &&= $x), do { $z = 9; "d" }; print "$s\n";
