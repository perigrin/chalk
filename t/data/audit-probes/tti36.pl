my $s = ""; for my $x (1, "a", undef, [1], {}, sub { 1 }, \1) { $s .= !defined $x ? "u" : ref $x ? substr(ref($x), 0, 1) : $x =~ /^\d+$/ ? "n" : "s" } print "$s\n";
