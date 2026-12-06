my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } print join(",", sort(@{$o->{l}}, c())), "\n";
