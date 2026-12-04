my $x = "a\n"; my $s = join ",", map { $_ // "u" } chomp($x), do { $x = 9; "d" }; print "$s\n";
