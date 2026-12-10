sub f { return ('ab', 'cd') } for my $e (f(), 'ef') { $e =~ s/./X/ unless $e eq 'ef'; print "[$e]" } print "\n";
