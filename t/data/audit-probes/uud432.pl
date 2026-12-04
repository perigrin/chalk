my $x = "a"; my $s = join ",", map { $_ // "u" } lc($x), do { $x = 9; "d" }; print "$s\n";
