my @o; my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e .= '!'; push @o, $e; print "<@o>"; print "[$e]" } print "[$h{a}$h{b}]\n";
