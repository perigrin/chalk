sub f { return ('ab') } for my $e (f()) { $e =~ s/a/A/; print length($e), "\n" }
