sub t { my $x = shift; $x // e0() } sub e0 { () } my @a = t(1); my @b = t(undef); print scalar(@a), scalar(@b), "\n";
