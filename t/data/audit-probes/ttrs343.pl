sub t { my $x = shift; return $x ? e0() : "n" } sub e0 { () } my @a = t(1); print scalar(@a), "\n";
