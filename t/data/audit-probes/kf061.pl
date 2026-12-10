sub f { return ('1', '2') } for my $e (f()) { $e += 10; print "[$e]" } print "\n";
