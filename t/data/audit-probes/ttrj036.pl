my $x = 5; sub o :lvalue { $x } my $r = \o(); $$r = 7; print "$x\n";
