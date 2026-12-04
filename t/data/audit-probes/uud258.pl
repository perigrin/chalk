my $x = 1; my $s = join ",", map { $_ // "u" } (1 ? $x : 0), do { $x = 9; "d" }; print "$s\n";
