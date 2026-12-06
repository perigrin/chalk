my $x = 1; sub lv :lvalue { $x } my $r = \lv(); $$r = 9; ($x, my $y) = (lv(), lv() + 1); print "$x $y\n";
