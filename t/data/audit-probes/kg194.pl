sub g { $_[0] .= '!' } sub f { return ('ab', 'cd') } my $u; for my $e (f()) { g($u // $e); print "[$e]" } print "\n";
