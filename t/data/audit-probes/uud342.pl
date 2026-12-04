my $x = 1; my $s = join ",", map { $_ // "u" } eval { $x }, do { $x = 9; "d" }; print "$s\n";
