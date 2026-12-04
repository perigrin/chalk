my %h = (l => [1, 2]); sub c { $h{l}[1] = 9; "c" } sub r { return (@{$h{l}}, c()) } print join(",", r()), "\n";
