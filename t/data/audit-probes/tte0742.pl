"a" =~ /(a)/; sub c { "b" =~ /(b)/; "c" } my $s = $1 . "," . c(); print "$s\n";
