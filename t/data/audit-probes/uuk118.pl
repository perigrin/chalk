my $x = 1; my $r = \$x; my @l = map { $_ // "u" } ${$r}, do { $$r = 9; "d" }; print join(",", @l), "\n";
