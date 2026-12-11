my %h = (a => 'x', b => 'y'); for my $e (sort { $a cmp $b } @h{qw(a b)}) { $e .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
