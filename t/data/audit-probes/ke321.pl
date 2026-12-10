sub f { return ('ab') } for my $e (f()) { my $t = $e =~ tr/a-z/A-Z/r; print "$t $e\n" }
