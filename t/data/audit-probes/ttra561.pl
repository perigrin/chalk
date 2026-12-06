my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } sub r { return (@{$o->{l}}, c(), @{$o->{l}}) } print join(",", r()), "\n";
