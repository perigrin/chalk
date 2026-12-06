my $s = "hello"; sub mid :lvalue { substr($s, 1, 3) } mid() = "ipp"; print "$s\n";
