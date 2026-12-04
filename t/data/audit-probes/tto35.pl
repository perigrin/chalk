sub c1 { my $x = shift; return "t" if $x; return e0() } sub e0 { () } my @a = c1(0); print scalar(@a), "\n";
