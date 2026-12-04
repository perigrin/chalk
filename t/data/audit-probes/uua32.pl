my $s = "a b"; print $s =~ /a b/x ? "y" : "n", $s =~ /a\ b/x ? "y" : "n", "\n";
