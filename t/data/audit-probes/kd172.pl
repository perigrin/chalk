our %h = (k => 0); sub f { $h{k} } my @o; for my $i (1 .. 3) { local $h{k} = $i; push @o, f() } print "@o $h{k}\n";
