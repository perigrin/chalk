my $d = {}; $d->{a}[1]{b} = 'v'; print ref $d->{a}, scalar @{ $d->{a} }, "\n";
