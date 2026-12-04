my $x = "a"; sub f { $_[0] =~ s/a/b/; $_[0] } print f($x), $x, "\n"; my $y = "a"; print f("$y"), $y, "\n";
