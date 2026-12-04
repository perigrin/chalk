sub c1 { my $x = shift; return "t" if $x; my @r = e0(); @r } sub e0 { () } my @a = c1(0); print scalar(@a), "\n";
