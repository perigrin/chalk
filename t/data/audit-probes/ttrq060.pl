my $x = 10; sub lv :lvalue { $x } lv() = 20; lv() += 5; print "$x\n";
