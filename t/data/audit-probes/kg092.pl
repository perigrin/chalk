my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e .= '!'; printf "<%s %s>", $e, "x"; print "[$e]" } print "[$h{a}$h{b}]\n";
