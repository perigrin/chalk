my $x = 1; sub lv :lvalue { $x } for (lv()) { $_ = 7 } print "$x\n";
