my %h = (a => 'abc', b => 'cde'); for my $e (@h{qw(a b)}) { substr($e, 0, 1, ''); print "[$e]" } print "[$h{a}$h{b}]\n";
