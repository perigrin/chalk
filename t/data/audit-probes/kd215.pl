my $b = { w => 0 }; sub g { $b->{w} } sub f { local $b->{w} = 1; g() } print f(), g(), "\n";
