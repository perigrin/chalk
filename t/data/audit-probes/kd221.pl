my $b = { d => 1 }; sub f { local $b->{d} = 5; local $b->{d} = 6; $b->{d} } print f(), " $b->{d}\n";
