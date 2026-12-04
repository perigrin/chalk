sub f { wantarray ? "l" : "s" } my %h = (k => f()); my ($p) = f(); my $q = (f())[0]; my $r = f() . ""; print "$h{k}$p$q$r\n";
