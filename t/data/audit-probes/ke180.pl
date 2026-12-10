sub f { return ('ab') } for my $e (f()) { $e =~ s/a/A/; $e .= 'z'; print "$e\n" }
