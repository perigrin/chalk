sub w { print wantarray ? "list" : defined(wantarray) ? "scalar" : "void", "\n" } w(); my $s = w(); my @l = w();
