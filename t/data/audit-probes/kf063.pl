my %h = (a => 5, b => 6); for my $e (@h{qw(a b)}) { $e *= 2; print "[$e]" } print "[$h{a}$h{b}]\n";
