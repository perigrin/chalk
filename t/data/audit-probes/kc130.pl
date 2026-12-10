my %h = (a => 1, b => 2, c => 3); for my $k (sort keys %h) { delete $h{$k} if $k ne 'b'; $h{"n$k"} = 1 if $k eq 'a' } print join(',', sort keys %h), "\n";
