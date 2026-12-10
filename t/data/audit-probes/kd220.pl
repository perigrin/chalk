my $b = {}; sub f { local $b->{k} = 1; exists $b->{k} ? 1 : 0 } print f(), exists $b->{k} ? 1 : 0, "\n";
