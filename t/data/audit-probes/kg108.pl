use feature "say"; my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e .= '!'; say "<$e>"; print "[$e]" } print "[$h{a}$h{b}]\n";
