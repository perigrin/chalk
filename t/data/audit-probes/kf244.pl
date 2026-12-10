sub f { return ('ab', 'cd') } my $c = 1; for my $e ($c ? f() : ()) { $e =~ s/./X/; print "[$e]" } print "\n";
