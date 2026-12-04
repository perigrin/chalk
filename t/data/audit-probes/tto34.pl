sub c1 { my $x = shift; return "t" if $x; e2() } sub e2 { my @e = (1, 2); @e } my @a = c1(0); print scalar(@a), "\n";
