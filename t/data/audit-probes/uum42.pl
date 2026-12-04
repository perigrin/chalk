sub e1 { () } print "a", e1(), "b", scalar(e1()) // "u", "\n"; my @a = (e1()) x 3; my $j = join ",", e1(), "x", e1(); my $str = "@{[ e1() ]}"; print scalar(@a), "$j [$str]\n";
