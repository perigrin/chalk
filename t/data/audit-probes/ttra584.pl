my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } my @t = grep { defined } (@{$o->{l}}, c()); print "@t\n";
