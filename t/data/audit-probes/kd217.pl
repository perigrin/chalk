my $b = { m => 'o' }; sub f { local $b->{m} = 'L'; $b->{m} .= 'z'; my $r = $b->{m}; return $r } print f(), " $b->{m}\n";
