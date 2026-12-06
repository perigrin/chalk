my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } sub r { my $k = shift; return $k ? (@{$o->{l}}, c()) : () } print join(",", r(1)), "\n";
