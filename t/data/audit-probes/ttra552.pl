my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } sub r { if ($_[0]) { return (@{$o->{l}}, c()) } return } print join(",", r(1)), "\n";
