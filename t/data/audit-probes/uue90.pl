my $s = "abc"; if ($s =~ /(b)/) { print "$`|$&|$'|$1|$+|@-|@+\n" } if ("xyz" =~ /(?<first>x)(?<second>y)/) { print "$+{first}$+{second}", scalar(keys %+), "\n" }
