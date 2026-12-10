sub f { return ('ab', 'cd') } for my $e (f()) { utf8::upgrade($e); print "[$e]" } print "\n";
