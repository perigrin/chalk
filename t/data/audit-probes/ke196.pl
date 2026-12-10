sub f { return ('ab', 'cd') } sub g { for my $e (f()) { $e =~ s/./X/; return $e } } print g(), "\n";
