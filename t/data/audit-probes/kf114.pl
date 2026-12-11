my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { if (1) { substr($e, 0, 1, 'Q') } } print "[$h{a}$h{b}]\n";
