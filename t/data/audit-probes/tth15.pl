my $s = "a.b*c"; my $q = quotemeta($s); my $m = "xa.b*cx" =~ /\Q$s\E/ ? "y" : "n"; my $n = "xaXbbbcx" =~ /$s/ ? "y" : "n"; print "$q $m$n\n";
