sub f { return ('ab', 'cd') } for my $e (f()) { my $c = sub { $e .= '!' }; print "<$e>"; $c->(); print "[$e]"; } print "\n";
