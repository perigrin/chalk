sub f { wantarray ? "l" : "s" } sub g { "@_" } print g(f()), g(scalar f()), "\n"; my $r = \(f()); print $$r, "\n";
