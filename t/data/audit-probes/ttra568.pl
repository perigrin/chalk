my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } printf("%s-%s-%s\n", @{$o->{l}}, c(), "z");
