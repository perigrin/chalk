my $x = 1; for my $e ($x) { my $f = sub { $x .= "a" }; $f->(); print "$e\n" }
