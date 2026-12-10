my $b = { x => 1 }; sub f { local $b->{x} = 2; return sub { $b->{x} } } my $c = f(); print $c->(), "\n";
