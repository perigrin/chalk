my $x = "a"; sub c { undef $x; "c" } my $s = (defined($x)) . c(); print "$s\n";
