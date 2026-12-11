my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { my $c = sub { $e .= '!' }; print "<$e>"; $c->(); print "[$e]"; } print "[$h{a}$h{b}]\n";
