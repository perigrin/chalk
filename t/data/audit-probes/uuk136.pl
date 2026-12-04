my $x = 1; my %r = (k => \$x); my @l = map { $_ // "u" } ${$r{k}}, do { $x = 9; "d" }; print join(",", @l), "\n";
