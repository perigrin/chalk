my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } for my $e (@{$o->{l}}, c()) { print "$e," } print "\n";
