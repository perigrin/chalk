sub f { return ('ab') } for my $e (f()) { if (1) { $e =~ s/a/A/ } print "$e\n" }
