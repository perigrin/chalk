my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { eval { die [$e] }; print "<$@->[0]>"; $e .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
