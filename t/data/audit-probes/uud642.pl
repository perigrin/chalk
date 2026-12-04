"a" =~ /(a)/; my $s = join ",", map { $_ // "u" } $&, do { "b" =~ /(b)/; "d" }; print "$s\n";
