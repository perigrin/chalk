sub w { wantarray ? "l" : "s" } sub t { return (w(), w())[1] } sub t2 { my $v = w(); $v } print t(), t2(), "\n";
