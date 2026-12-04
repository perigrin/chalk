sub c1 { my $x = shift; return ("t", "u") if $x; e0() } sub e0 { () } my @a = (c1(0), c1(1)); print scalar(@a), "\n";
