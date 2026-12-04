sub f { wantarray ? "l" : "s" } my $s = f() x 2; my @l = (f()) x 2; my $t = -f(); print "$s@l", join("", f()), f() . f(), "\n";
