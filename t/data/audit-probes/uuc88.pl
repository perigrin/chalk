sub f { wantarray ? "l" : defined(wantarray) ? "s" : "v" } my @a = f(); my $s = f(); print "$a[0]$s\n"; f();
