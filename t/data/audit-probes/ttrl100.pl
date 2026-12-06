sub w { wantarray ? "list" : defined(wantarray) ? "scalar" : "void" } my @l = w(); my $s = w(); print "$l[0] $s\n";
