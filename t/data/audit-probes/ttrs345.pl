sub t { my $x = shift; $x || e0() } sub e0 { () } my @a = t(1); my @b = t(0); print scalar(@a), scalar(@b), "\n";
