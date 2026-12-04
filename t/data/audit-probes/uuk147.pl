my $x = 1; sub rf { \$x } sub c { $x = 9; "c" } my @l = (${rf()}, c()); print join(",", map { $_ // "u" } @l), "\n";
