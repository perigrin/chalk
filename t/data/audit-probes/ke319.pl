sub f { return ('ab') } for my $e (f()) { do { $e =~ tr/a/A/ }; print "$e\n" }
