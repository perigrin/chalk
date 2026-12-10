my $b = { d => 1 }; sub f { for my $i (1 .. 2) { local $b->{d} = $b->{d} * 10 } $b->{d} } print f(), "\n";
