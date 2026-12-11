my %h = (ab => 1, cd => 2); my %k = (a => 'ab', b => 'cd'); for my $e (@k{qw(a b)}) { print "<$h{$e}>"; $e .= '!'; print "[$e]" } print "[$k{a}$k{b}]\n";
