my $s = ""; for my $w (qw(apple bob cat)) { my $k = do { $w =~ /^a/ ? "A" : $w =~ /^b/ ? "B" : "?" }; $s .= $k } print "$s\n";
