sub f { return ('ab') } for my $e (f()) { $e =~ s/a/uc 'x'/e; print "$e\n" }
