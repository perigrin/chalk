my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e .= '!'; print join(",", "<", $e, ">"); print "[$e]" } print "[$h{a}$h{b}]\n";
