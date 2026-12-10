my $b = { m => 'o' }; sub f { local $b->{m}; return defined $b->{m} ? 'd' : 'u' } print f(), " $b->{m}\n";
