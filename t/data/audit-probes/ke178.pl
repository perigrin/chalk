sub f { return ('ab') } for my $e (f()) { $e =~ s/a/A/; my $t = $e; print "$t\n" }
