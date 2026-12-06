my $x = "a"; sub c { $x =~ /a/g; "c" } my $s = (pos($x)) . c(); print "$s\n";
