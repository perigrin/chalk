my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { for my $f ($e) { $f .= '!' } print "[$e]"; } print "[$h{a}$h{b}]\n";
