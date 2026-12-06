my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } sub r { do { (@{$o->{l}}, c()) } } print join(",", r()), "\n";
