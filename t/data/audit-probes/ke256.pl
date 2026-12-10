sub f { return ('ab') } my $p = 'a'; for my $e (f()) { $e =~ s/$p/P/; print "$e\n" }
