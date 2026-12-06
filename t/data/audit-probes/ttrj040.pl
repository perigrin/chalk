my $x = 5; sub o :lvalue { $x } o() =~ s/5/6/; print "$x\n";
