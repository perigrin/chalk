my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } sub r { my @k = (1); for my $i (@k) { return (@{$o->{l}}, c()) } } print join(",", r()), "\n";
