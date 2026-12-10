sub f { return ('ab', 'cd') } for my $e (f()) { if ($e =~ s/a/A/) { print "y" } print "[$e]" } print "\n";
