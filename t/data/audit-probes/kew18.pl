sub f { return ('ab', 'cd') } for my $e (f()) { $e =~ s/b/B/ for 1..2; print "[$e]" } print "\n";
