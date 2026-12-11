sub f { return ('ab', 'cd') } my $g = sub { $_[0] .= '!' }; for my $e (f()) { $g->($e); print "[$e]" } print "\n";
