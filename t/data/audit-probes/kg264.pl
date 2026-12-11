sub f { return ('ab', 'cd') } for my $e (f()) { my @x = map { $_ .= '!' } $e; print "[$e]"; } print "\n";
