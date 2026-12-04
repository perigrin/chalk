"a" =~ /(?<n>a)/; my $s = join ",", map { $_ // "u" } $+{n}, do { "b" =~ /(?<n>b)/; "d" }; print "$s\n";
