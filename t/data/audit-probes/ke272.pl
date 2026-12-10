my %h = (a => 1, b => 2, c => 3); for my $k (sort keys %h) { delete $h{$k} if $k eq 'b'; print join(',', map { "$_=$h{$_}" } sort keys %h), ' ' } print "\n";
