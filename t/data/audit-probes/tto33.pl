sub c1 { my $x = shift; return "t" if $x; e2() } sub e2 { (1, 2) } my @a = c1(0); print scalar(@a), "\n";
