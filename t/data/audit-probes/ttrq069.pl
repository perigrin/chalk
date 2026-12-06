my $x = "a"; sub lv :lvalue { $x } lv() =~ s/a/b/; lv() x= 2; print "$x\n";
