sub f { return ('ab') } for my $e (f()) { undef $e; print defined $e ? "d\n" : "u\n" }
