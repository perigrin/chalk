my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { vec($e, 0, 8) = 81; print "[$e]"; } print "[$h{a}$h{b}]\n";
