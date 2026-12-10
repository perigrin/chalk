sub f { return ('ab', 'cd') } for my $e (f()) { $e =~ s/./X/ } print "ok\n";
