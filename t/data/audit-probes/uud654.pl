"ab" =~ /(a)/; my $s = join ",", map { $_ // "u" } $+[0], do { "ab" =~ /(ab)/; "d" }; print "$s\n";
