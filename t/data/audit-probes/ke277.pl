my %h = (a => 'x'); for my $e ($h{a}) { delete $h{a}; print exists $h{a} ? 'e' : 'n', " $e\n" }
