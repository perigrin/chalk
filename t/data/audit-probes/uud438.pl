my $x = "a"; my $s = join ",", map { $_ // "u" } substr($x, 0, 1), do { $x = 9; "d" }; print "$s\n";
