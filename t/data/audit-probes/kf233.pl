sub f { return ('ab', 'cd') } my @t; for my $e (@t = f()) { $e =~ s/./X/; print "[$e]" } print "[@t]\n";
