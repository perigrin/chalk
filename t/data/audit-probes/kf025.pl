my %h = (a => "ab\n", b => "cd\n"); for my $e (@h{qw(a b)}) { chomp $e; print "[$e]" } print "[$h{a}$h{b}]\n";
