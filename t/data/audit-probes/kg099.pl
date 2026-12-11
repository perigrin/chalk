my @o; my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { push @o, $e; print "<@o>"; $e .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
