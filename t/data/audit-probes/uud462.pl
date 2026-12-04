my $x = "ab"; my $s = join ",", map { $_ // "u" } chop($x), do { $x = 9; "d" }; print "$s\n";
