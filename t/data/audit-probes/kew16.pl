sub f { return ('ab', 'cd') } for my $e (f()) { $e =~ s/(.)/<$1>/g; print "[$e]" } print "\n";
