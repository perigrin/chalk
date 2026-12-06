my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } sub f { join ",", @_ } my @w = (@{$o->{l}}, c()); print f(@w), "\n";
