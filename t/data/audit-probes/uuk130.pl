my $x = 1; my @r = (\$x); my @l = map { $_ // "u" } ${$r[0]}, do { $x = 9; "d" }; print join(",", @l), "\n";
