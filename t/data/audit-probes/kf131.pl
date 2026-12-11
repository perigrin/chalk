my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { substr($e, -1, 1, 'Q'); print "[$e]" } print "[$h{a}$h{b}]\n";
