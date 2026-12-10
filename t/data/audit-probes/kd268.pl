my $c = { v => 1, next => { v => 2, next => { v => 3 } } }; my $s = 0; for (my $p = $c; $p; $p = $p->{next}) { $s += $p->{v}; $p->{v} = 0 } print "$s $c->{next}{v}\n";
