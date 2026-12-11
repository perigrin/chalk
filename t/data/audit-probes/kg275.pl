sub f { return ('ab', 'cd') } for my $e (f()) { open my $fh, '<', \"zz"; read $fh, $e, 1, 2; print "[$e]"; } print "\n";
