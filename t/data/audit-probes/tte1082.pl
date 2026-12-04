my $x = 1; sub w { $_[0] = 9 } sub c { w($x); "c" } my $s = $x . "," . c(); print "$s\n";
