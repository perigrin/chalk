my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } print sprintf("%s-%s-%s", @{$o->{l}}, c(), "z"), "\n";
