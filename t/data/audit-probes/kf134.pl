sub g { $_[0] .= '!' } sub f { return ('ab', 'cd') } my $t = ''; for my $e (f()) { g($e); $t .= $e } print "[$t]\n";
