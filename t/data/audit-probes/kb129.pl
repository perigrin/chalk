my $h = {}; my $set = sub { $h->{ $_[0] } = $_[1] }; $set->(a => 1); $h = { b => 2 }; $set->(c => 3); print join(',', sort keys %$h), "\n";
