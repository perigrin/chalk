my $x = 1; sub lv :lvalue { $x } (lv(), my $z) = (5, 6); print "$x $z\n";
