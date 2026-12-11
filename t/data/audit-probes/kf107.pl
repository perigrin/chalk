my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { my $s = substr($e, 0, 1, 'Q'); print "[$s$e]" } print "[$h{a}$h{b}]\n";
