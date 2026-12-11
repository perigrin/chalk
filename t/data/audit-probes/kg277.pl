my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { ($e, my $t) = ('z', 1); print "[$e]"; } print "[$h{a}$h{b}]\n";
