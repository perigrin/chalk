my $x = 1; my $z = 0; my $s = join ",", map { $_ // "u" } ($z or $x), do { $x = 9; "d" }; print "$s\n";
