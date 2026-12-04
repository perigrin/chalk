my $s = "abab abba"; my @m = $s =~ /(a)(b)\2\1/; my @n = $s =~ /(ab)\1/; my @o = $s =~ /(?<x>a)\k<x>?b/; print "@m|@n|@o\n";
