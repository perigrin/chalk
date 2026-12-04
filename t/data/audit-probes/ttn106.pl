sub c1 { my $x = shift; return "t" if $x; (e0(), e0()) } sub e0 { return } my @a = c1(0); print scalar(@a), "\n";
