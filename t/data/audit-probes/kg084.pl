my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e .= '!'; printf STDOUT "<%s>", $e; print "[$e]" } print "[$h{a}$h{b}]\n";
