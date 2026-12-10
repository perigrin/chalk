sub f { return ('ab', 'cd') } for my $e (do { my @t = f(); @t }) { $e =~ s/./X/; print "[$e]" } print "\n";
