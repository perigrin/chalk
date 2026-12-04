sub c1 { my $x = shift; return "t" if $x; e0() } sub e0 { my @e; @e } my @a = c1(0); print scalar(@a), "\n";
