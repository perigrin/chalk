my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } sub f { join ",", @_ } sub t { @_ = (@{$o->{l}}, c()); goto &f } print t(), "\n";
