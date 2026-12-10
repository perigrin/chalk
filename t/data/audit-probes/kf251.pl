sub f { my @t = ('ab', 'cd'); return @t } for my $e (f()) { $e =~ s/./X/; print "[$e]" } print "\n";
