my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { printf "<%s|%s>", $e, $e; $e .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
