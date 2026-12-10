my %h = (a => 'ab', b => 'cd'); my $k = 'b'; for my $e (@h{'a', $k}) { substr($e, 1, 1, 'Q') } print "[$h{a}$h{b}]\n";
