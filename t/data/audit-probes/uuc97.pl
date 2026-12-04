sub f { wantarray ? "l" : "s" } for my $e (f()) { print $e } print f() for 1; print map({ f() } 1), grep({ f() eq "s" } 1), "\n";
