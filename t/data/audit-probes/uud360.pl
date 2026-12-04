my $x = 1; my $s = join ",", map { $_ // "u" } do { $x if 1 }, do { $x = 9; "d" }; print "$s\n";
