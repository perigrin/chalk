sub f { wantarray ? "l" : "s" } my $m = "f"; my @a = main->$m; my $s = main->f; my $c = \&f; my @b = $c->(); my $t = &$c; print "@a$s@b$t\n";
