my $d = {}; $d->{x}[2]{y} = 'v'; print ref($d->{x}), scalar(@{ $d->{x} }), ref($d->{x}[2]), "\n";
