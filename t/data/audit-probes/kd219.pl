my $b = { c => [1] }; sub f { local $b->{c} = [ @{ $b->{c} }, 2 ]; push @{ $b->{c} }, 3; scalar @{ $b->{c} } } print f(), ' ', scalar @{ $b->{c} }, "\n";
