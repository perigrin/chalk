my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } sub r { return wantarray ? (@{$o->{l}}, c()) : 0 } print join(",", r()), "\n";
