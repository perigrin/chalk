my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } local $, = "-"; local $\ = "\n"; print @{$o->{l}}, c();
