my $x = 1; sub w { $_[0] = 9 } sub c { w($x); "c" } print sprintf("%s|%s", $x, c()), "\n";
