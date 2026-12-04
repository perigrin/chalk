sub f { wantarray ? "l" : defined(wantarray) ? "s" : "v" } sub g { return f() } my @a = g(); my $s = g(); print "$a[0]$s\n";
