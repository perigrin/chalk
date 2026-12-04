my $x = 1; my $o = {k => \$x}; my @l = map { $_ // "u" } ${$o->{k}}, do { $x = 9; "d" }; print join(",", @l), "\n";
