sub f { my $x = shift // "dflt"; my $y = shift || "dy"; "$x$y" } print f(), f(0, 0), f("a", "b"), "\n";
