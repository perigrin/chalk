sub g { $_[0] .= '!' } sub f { return ('ab') } for my $e (f()) { g($e); print length($e), "\n" }
