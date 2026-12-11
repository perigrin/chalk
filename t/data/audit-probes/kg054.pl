sub f { return ('ab', 'cd') } for my $e (f()) { print unpack("A*", pack("A*", $e)); $e .= '!'; print "[$e]" } print "\n";
