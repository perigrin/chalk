sub run { $_[0]->() } sub f { return ('ab', 'cd') } for my $e (f()) { my $c = sub { $e .= '!' }; run($c); print "[$e]"; } print "\n";
