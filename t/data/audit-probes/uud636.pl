"a" =~ /(a)/; my $s = join ",", map { $_ // "u" } $1, do { "b" =~ /(b)/; "d" }; print "$s\n";
