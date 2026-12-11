my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e .= '!'; eval { die [$e] }; print "<$@->[0]>"; print "[$e]" } print "[$h{a}$h{b}]\n";
