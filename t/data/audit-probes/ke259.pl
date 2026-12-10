sub f { return [ 'ab' ] } for my $e (@{ f() }) { $e =~ s/a/A/; print "$e\n" }
