my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } sub r { return (@{$o->{l}}, c()) } my ($p, $q, $s) = r(); print join(",", map { $_ // "u" } $p, $q, $s), "\n";
