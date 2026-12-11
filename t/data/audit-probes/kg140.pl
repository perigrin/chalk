my %h = (a => 1, b => 2); for my $e (@h{qw(a b)}) { my $s = sprintf("ab%n", $e); print "[$e]" } print "[$h{a}$h{b}]\n";
