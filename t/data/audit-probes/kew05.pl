sub f { return ('ab', 'cd') } for my $e (f()) { my $n = $e =~ s/a/A/r; print "[$n $e]" } print "\n";
