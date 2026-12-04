my $x = \my $y; $y = 1;  my $s = join ",", map { $_ // "u" } $$x, do { $y = 9; "d" }; print "$s\n";
