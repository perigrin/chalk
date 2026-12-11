my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { print lc($e), uc $e; $e .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
