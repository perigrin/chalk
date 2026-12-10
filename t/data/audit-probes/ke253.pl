sub f { return ('ab') } for my $e (f()) { $e = reverse $e; $e =~ s/b/B/; print "$e\n" }
