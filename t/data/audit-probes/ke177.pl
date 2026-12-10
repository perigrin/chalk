sub f { return ('aab') } for my $e (f()) { $e =~ s/a/A/g; print "$e\n" }
