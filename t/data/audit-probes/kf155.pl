sub f { return ('ab', 'cd') } for my $e (f()) { (sub { $_[0] .= '!' })->($e); print "[$e]" } print "\n";
