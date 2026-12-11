sub f { return ('ab', 'cd') } for my $e (f()) { for my $f ($e) { $f .= '!' } print "[$e]"; } print "\n";
