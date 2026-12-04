sub f { wantarray ? "l" : "s" } my @a = (1); push @a, f(); my $s = "@{[ f() ]}" . f(); print "@a$s", f() ? "t" : "f", "\n";
