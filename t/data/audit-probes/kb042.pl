my %h; my $r = \%h; $r->{x} = 1; my @k = keys $r->%*; delete $r->{x}; print scalar(@k), scalar(keys %h), "\n";
