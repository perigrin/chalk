my %m; my $memo = $m{body}{k} //= {}; $memo->{seen} = 1; my $again = $m{body}{k} //= { new => 1 }; print join(',', sort keys %$again), "\n";
