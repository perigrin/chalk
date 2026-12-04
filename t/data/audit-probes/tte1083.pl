my $x = 1; sub w { $_[0] = 9 } sub c { w($x); "c" } my @o; for my $e ($x, c()) { push @o, $e // "u" } print "@o\n";
