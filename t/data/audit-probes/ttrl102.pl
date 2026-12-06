sub w { wantarray ? "l" : "s" } sub v { w() } sub u { return w() } my @l = (v(), u()); my $s = v() . u(); print "@l $s\n";
