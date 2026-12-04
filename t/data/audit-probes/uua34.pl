my $s = "A\nb"; print $s =~ /^b/m ? "y" : "n", $s =~ /^b/ ? "y" : "n", $s =~ /A.b/s ? "y" : "n", $s =~ /A.b/ ? "y" : "n", $s =~ /a/i ? "y" : "n", "\n";
