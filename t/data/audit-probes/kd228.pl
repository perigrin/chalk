my $b = { st => 'o' }; sub f { local $b->{st} = 'L'; eval { die "e\n" }; $b->{st} } print f(), " $b->{st}\n";
