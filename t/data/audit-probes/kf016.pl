my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e x= 2; print "[$e]" } print "[$h{a}$h{b}]\n";
