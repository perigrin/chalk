my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { my $s = sprintf("<%vd>", $e); print $s; $e .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
