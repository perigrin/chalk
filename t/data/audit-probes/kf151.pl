sub g { $_[0] .= '!' } sub f { return ('ab', 'cd') } for my $e (f()) { g($e) if $e =~ /a/; print "[$e]" } print "\n";
