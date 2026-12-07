sub w { wantarray ? "list" : defined(wantarray) ? "scalar" : "void" } my @a = w(); my $s = w(); w(); print "$a[0] $s\n";
