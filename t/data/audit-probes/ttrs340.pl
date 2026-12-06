sub t { my ($f, $x) = @_; $x ? e0() : "n" } sub e0 { () } my @a = t(0, 1); print scalar(@a), "\n";
