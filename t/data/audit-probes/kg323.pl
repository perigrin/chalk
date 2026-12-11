my %h = (a => 'ab'); for my $e (@h{qw(a)}) { my $c = sub { $e .= '!' }; $c->(); $c->(); print "[$e]" } print "[$h{a}]\n";
