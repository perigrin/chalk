my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e .= '!'; my $s = sprintf("<%vd>", $e); print $s; print "[$e]" } print "[$h{a}$h{b}]\n";
