sub t { my ($f, $x) = @_; $x ? "n" : e0() } sub e0 { () } my @a = t(0, 0); print scalar(@a), "\n";
