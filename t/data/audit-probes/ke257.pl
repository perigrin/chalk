sub f { return ('a b c') } for my $e (f()) { $e =~ s/ //g; print "$e\n" }
