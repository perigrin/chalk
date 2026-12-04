my $s = "Hello World"; my @m = $s =~ / (?<first> \w+ ) \s+ (\w+) /x; my $i = $s =~ /hello/i ? "i" : "n"; my $c = $s =~ /hello/ ? "c" : "n"; print "@m $i$c\n";
