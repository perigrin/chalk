my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { my @x = map { $_ .= '!' } $e; print "[$e]"; } print "[$h{a}$h{b}]\n";
