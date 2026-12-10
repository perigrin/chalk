sub f { return ('ab', 'cd') } for my $e (f()) { my $n = ($e =~ tr/a-c//); print "[$n $e]" } print "\n";
