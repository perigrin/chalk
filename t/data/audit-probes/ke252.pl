sub f { return ('ab') } for my $e (f()) { substr($e, 0, 1) = 'X'; print "$e\n" }
