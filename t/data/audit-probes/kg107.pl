use feature "say"; my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { say "<$e>"; $e .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
