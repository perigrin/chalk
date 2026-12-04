my $x = 1; my $s = join ",", map { $_ // "u" } do { unless (0) { $x } else { 0 } }, do { $x = 9; "d" }; print "$s\n";
