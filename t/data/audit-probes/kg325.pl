my %h = (a => 'ab', b => 'cd'); for my ($p, $q) (@h{qw(a b)}) { $q .= '!'; print "[$p$q]" } print "[$h{a}$h{b}]\n";
