sub f { return ('ab', 'cd') } for my $e (f()) { my $n = $e =~ tr/a/A/r; print "[$n $e]" } print "\n";
