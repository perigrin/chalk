my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { substr($e, 0, 1, 'Q'); $e =~ s/b/B/; print "[$e]" } print "[$h{a}$h{b}]\n";
