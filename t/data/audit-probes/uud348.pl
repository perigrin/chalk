my $x = 1; my $s = join ",", map { $_ // "u" } do { my $t = 0; $x }, do { $x = 9; "d" }; print "$s\n";
