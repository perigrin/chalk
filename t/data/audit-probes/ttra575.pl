my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } my ($p, @rest) = (@{$o->{l}}, c()); print "$p @rest\n";
