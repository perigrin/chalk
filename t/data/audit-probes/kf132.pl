my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { substr($e, 0, 0, 'Q') for 1; print "[$e]" } print "[$h{a}$h{b}]\n";
