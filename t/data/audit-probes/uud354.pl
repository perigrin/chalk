my $x = 1; my $s = join ",", map { $_ // "u" } do { if (1) { $x } }, do { $x = 9; "d" }; print "$s\n";
