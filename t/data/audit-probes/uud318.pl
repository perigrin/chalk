my $x = 1; my $z; my $s = join ",", map { $_ // "u" } ($z //= $x), do { $z = 9; "d" }; print "$s\n";
