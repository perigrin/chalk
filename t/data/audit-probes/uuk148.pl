my $x = 1; sub rf { \$x } my @l = map { $_ // "u" } ${rf()}, do { $x = 9; "d" }; print join(",", @l), "\n";
