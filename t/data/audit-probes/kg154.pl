my $c = 1; my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { printf "<%s>", $c ? $e : 'n'; $e .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
