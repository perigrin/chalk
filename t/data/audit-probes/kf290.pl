my %h = (a => 'ab'); for my $e (@h{qw(a)}, @h{qw(a)}) { substr($e, 0, 1, 'Q') } print "[$h{a}]\n";
